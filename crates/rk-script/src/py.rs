// Copyright (c) 2026 Mihnea Gîrbăcică (Mihnea8848)
// SPDX-License-Identifier: LicenseRef-PolyForm-Shield-1.0.0

//! The embedded Python: real CPython 3.12, the one tools/python/python.toml
//! pins, as Ren'Py uses. Script code (`$` lines, `python:` blocks and every
//! condition) runs in it, in a module named `store` that holds the story's
//! variables.
//!
//! Python starts isolated: it reads no environment variables, no user
//! site folder and nothing from the current folder, so what is installed on
//! the machine can not change how a story runs.
//!
//! Errors name the script line they come from. Compiled code carries the
//! script's file name and line numbers, so a traceback shows script lines,
//! and an error is placed at the innermost script frame.

use std::collections::HashMap;
use std::ffi::{CStr, CString};
use std::fmt;
use std::path::{Path, PathBuf};
use std::sync::{Mutex, OnceLock};

use pyo3::ffi;
use pyo3::prelude::*;
use pyo3::sync::PyOnceLock;

use crate::ast::PyCode;
use crate::lexer::PyExpr;

/// An error from script code.
#[derive(Clone, Debug, PartialEq, Eq)]
pub struct PyFailure {
    /// The script file and line it comes from.
    pub file: String,
    pub line: u32,
    /// One line, such as `NameError: name 'x' is not defined`.
    pub message: String,
    /// Python's full traceback.
    pub traceback: String,
}

impl fmt::Display for PyFailure {
    fn fmt(&self, f: &mut fmt::Formatter<'_>) -> fmt::Result {
        write!(f, "File \"{}\", line {}: {}", self.file, self.line, self.message)
    }
}

impl std::error::Error for PyFailure {}

/// A file that only a complete standard library has.
#[cfg(windows)]
const LANDMARK: &str = "Lib/os.py";
#[cfg(not(windows))]
const LANDMARK: &str = "lib/python3.12/os.py";

/// Where Python's standard library is: a `python` folder next to the
/// program, as a release ships it, or else the one this build was linked
/// against, for builds run in place.
pub fn python_home() -> PathBuf {
    if let Some(dir) = std::env::current_exe()
        .ok()
        .and_then(|e| e.parent().map(Path::to_path_buf))
    {
        let home = dir.join("python");
        if home.join(LANDMARK).is_file() {
            return home;
        }
    }
    PathBuf::from(env!("RK_PYTHON_HOME"))
}

static STARTED: OnceLock<Result<(), String>> = OnceLock::new();

/// Starts Python, once per process. Later calls return the first result.
pub fn start() -> Result<(), String> {
    STARTED.get_or_init(|| unsafe { start_at(&python_home()) }).clone()
}

#[cfg(windows)]
fn wide(path: &Path) -> Vec<u16> {
    use std::os::windows::ffi::OsStrExt;
    path.as_os_str().encode_wide().chain(Some(0)).collect()
}

#[cfg(not(windows))]
fn wide(path: &Path) -> Vec<u32> {
    path.to_string_lossy().chars().map(u32::from).chain(Some(0)).collect()
}

unsafe fn status_error(status: ffi::PyStatus) -> String {
    if status.err_msg.is_null() {
        "Python did not start".into()
    } else {
        format!(
            "Python did not start: {}",
            unsafe { CStr::from_ptr(status.err_msg) }.to_string_lossy()
        )
    }
}

unsafe fn start_at(home: &Path) -> Result<(), String> {
    unsafe {
        if ffi::Py_IsInitialized() != 0 {
            return Ok(());
        }
        if !home.join(LANDMARK).is_file() {
            return Err(format!("Python's standard library is not in {}", home.display()));
        }
        let mut config = std::mem::MaybeUninit::<ffi::PyConfig>::uninit();
        ffi::PyConfig_InitIsolatedConfig(config.as_mut_ptr());
        let config = config.as_mut_ptr();
        // The host handles Ctrl+C, not Python.
        (*config).install_signal_handlers = 0;
        let home = wide(home);
        let status = ffi::PyConfig_SetString(config, &mut (*config).home, home.as_ptr().cast());
        if ffi::PyStatus_Exception(status) != 0 {
            ffi::PyConfig_Clear(config);
            return Err(status_error(status));
        }
        let status = ffi::Py_InitializeFromConfig(config);
        ffi::PyConfig_Clear(config);
        if ffi::PyStatus_Exception(status) != 0 {
            return Err(status_error(status));
        }
        // Let go of the interpreter lock, so any thread can take it.
        ffi::PyEval_SaveThread();
    }
    Ok(())
}

/// The helpers in python/_rk.py, loaded once: loading them again would
/// run them again in the same module, and empty its state.
static HELPERS: PyOnceLock<Py<PyModule>> = PyOnceLock::new();

type CodeKey = (String, u32, &'static str, bool, String);

/// A story's Python: its store and the code compiled for it.
pub struct PyRuntime {
    helpers: Py<PyModule>,
    store: Py<PyAny>,
    builtins: Py<PyModule>,
    cache: Mutex<HashMap<CodeKey, Py<PyAny>>>,
}

impl PyRuntime {
    /// Starts Python if it has not started, and makes a new `store`.
    /// Only one runtime's store is `sys.modules["store"]`: the newest.
    pub fn new() -> Result<PyRuntime, String> {
        start()?;
        Python::attach(|py| {
            let helpers = HELPERS
                .get_or_try_init(py, || {
                    let source = CString::new(include_str!("python/_rk.py")).unwrap();
                    PyModule::from_code(py, &source, c"_rk.py", c"_rk").map(Bound::unbind)
                })?
                .bind(py)
                .clone();
            let store = helpers.getattr("new_store")?.call1(("store",))?;
            Ok(PyRuntime {
                builtins: py.import("builtins")?.unbind(),
                helpers: helpers.unbind(),
                store: store.unbind(),
                cache: Mutex::new(HashMap::new()),
            })
        })
        .map_err(|e: PyErr| format!("Python's helpers did not load: {e}"))
    }

    fn compile<'py>(
        &self,
        py: Python<'py>,
        source: &str,
        file: &str,
        line: u32,
        mode: &'static str,
        hide: bool,
    ) -> PyResult<Bound<'py, PyAny>> {
        let key = (file.to_string(), line, mode, hide, source.to_string());
        if let Some(code) = self.cache.lock().unwrap().get(&key) {
            return Ok(code.bind(py).clone());
        }
        let code = self
            .helpers
            .bind(py)
            .getattr("compile_code")?
            .call1((source, file, line, mode, hide))?;
        self.cache.lock().unwrap().insert(key, code.clone().unbind());
        Ok(code)
    }

    /// The `__dict__` of the store named `name` (`store` or `store.x`).
    fn globals<'py>(&self, py: Python<'py>, name: &str) -> PyResult<Bound<'py, PyAny>> {
        let store = self.store.bind(py);
        let module = if name == "store" {
            store.clone()
        } else {
            self.helpers.bind(py).getattr("sub_store")?.call1((store, name))?
        };
        module.getattr("__dict__")
    }

    fn failure(&self, py: Python<'_>, error: PyErr, file: &str, line: u32) -> PyFailure {
        let described = self
            .helpers
            .bind(py)
            .getattr("describe")
            .and_then(|d| d.call1((error.value(py), file, line)))
            .and_then(|r| r.extract::<(String, u32, String, String)>());
        match described {
            Ok((file, line, message, traceback)) => PyFailure {
                file,
                line,
                message,
                traceback,
            },
            Err(_) => PyFailure {
                file: file.into(),
                line,
                message: error.to_string(),
                traceback: String::new(),
            },
        }
    }

    /// Runs a `$` line or a `python:` block in the store named `store`.
    pub fn exec(&self, code: &PyCode, hide: bool, store: &str) -> Result<(), PyFailure> {
        Python::attach(|py| {
            let run = || -> PyResult<()> {
                let compiled = self.compile(py, &code.source, &code.file, code.line, "exec", hide)?;
                self.builtins
                    .bind(py)
                    .getattr("exec")?
                    .call1((compiled, self.globals(py, store)?))?;
                Ok(())
            };
            run().map_err(|e| self.failure(py, e, &code.file, code.line))
        })
    }

    /// Runs Python code from text, as at the start of a file.
    pub fn exec_source(&self, source: &str, file: &str, line: u32) -> Result<(), PyFailure> {
        self.exec(
            &PyCode {
                source: source.into(),
                file: file.into(),
                line,
            },
            false,
            "store",
        )
    }

    /// The value of an expression, in the store.
    pub fn eval(&self, expr: &PyExpr) -> Result<Py<PyAny>, PyFailure> {
        Python::attach(|py| self.eval_bound(py, expr).map(Bound::unbind))
    }

    fn eval_bound<'py>(&self, py: Python<'py>, expr: &PyExpr) -> Result<Bound<'py, PyAny>, PyFailure> {
        let run = || -> PyResult<Bound<'py, PyAny>> {
            let compiled = self.compile(py, &expr.text, &expr.file, expr.line, "eval", false)?;
            self.builtins
                .bind(py)
                .getattr("eval")?
                .call1((compiled, self.globals(py, "store")?))
        };
        run().map_err(|e| self.failure(py, e, &expr.file, expr.line))
    }

    /// Whether a condition is true, as Python's `bool()` says.
    pub fn eval_bool(&self, expr: &PyExpr) -> Result<bool, PyFailure> {
        Python::attach(|py| {
            let value = self.eval_bound(py, expr)?;
            value
                .is_truthy()
                .map_err(|e| self.failure(py, e, &expr.file, expr.line))
        })
    }

    /// The `repr()` of an expression, or the error as text. For tests and
    /// the console.
    pub fn repr(&self, text: &str) -> String {
        let expr = PyExpr {
            text: text.into(),
            file: "<repr>".into(),
            line: 1,
            span: Default::default(),
        };
        Python::attach(|py| match self.eval_bound(py, &expr) {
            Ok(v) => v.repr().map(|r| r.to_string()).unwrap_or_else(|e| e.to_string()),
            Err(e) => e.message,
        })
    }
}
