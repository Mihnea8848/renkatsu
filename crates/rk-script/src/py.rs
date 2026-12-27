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
use pyo3::sync::{MutexExt, PyOnceLock};

use crate::ast::PyCode;
use crate::lexer::PyExpr;
use crate::mistakes::Slip;

/// An error from script code.
#[derive(Clone, Debug, PartialEq, Eq, serde::Serialize, serde::Deserialize)]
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

/// Whether Python was started in this process. Reading a project never
/// starts it; only a trusted story does.
pub fn is_started() -> bool {
    STARTED.get().is_some()
}

/// Starts Python, once per process. Later calls return the first result.
pub fn start() -> Result<(), String> {
    STARTED.get_or_init(|| unsafe { start_at(&python_home()) }).clone()
}

/// Starts Python and gives its folder and version, for a check that a
/// release finds the Python it ships.
pub fn info() -> Result<(PathBuf, String), String> {
    start()?;
    let version = Python::attach(|_| Python::version_str().to_string());
    Ok((python_home(), version))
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

/// The Python modules Renkatsu adds, loaded once per process: loading
/// one again would run it again in the same module and empty its state.
struct Helpers {
    /// python/_rk.py: compiling and describing errors.
    rk: Py<PyModule>,
    /// python/_rk_renpy.py, as the module `renpy`.
    renpy: Py<PyModule>,
    jump: Py<PyAny>,
    call: Py<PyAny>,
    stop: Py<PyAny>,
    rollback: Py<PyAny>,
}

static HELPERS: PyOnceLock<Helpers> = PyOnceLock::new();

/// Held while the helpers load. Python may go to another thread meanwhile,
/// which would load them again and mix the two.
static LOADING: Mutex<()> = Mutex::new(());

fn load_module<'py>(py: Python<'py>, source: &str, file: &CStr, name: &CStr) -> PyResult<Bound<'py, PyModule>> {
    PyModule::from_code(py, &CString::new(source).unwrap(), file, name)
}

fn helpers(py: Python<'_>) -> PyResult<&Helpers> {
    if let Some(helpers) = HELPERS.get(py) {
        return Ok(helpers);
    }
    let _alone = LOADING.lock_py_attached(py).unwrap_or_else(|e| e.into_inner());
    HELPERS.get_or_try_init(py, || {
        crate::runtime::host_module(py)?;
        load_module(py, include_str!("python/_rk_wrap.py"), c"_rk_wrap.py", c"_rk_wrap")?;
        let rk = load_module(py, include_str!("python/_rk.py"), c"_rk.py", c"_rk")?;
        load_module(
            py,
            include_str!("python/_rk_modules.py"),
            c"_rk_modules.py",
            c"_rk_modules",
        )?;
        load_module(py, include_str!("python/_rk_subst.py"), c"_rk_subst.py", c"_rk_subst")?;
        load_module(
            py,
            include_str!("python/_rk_statements.py"),
            c"_rk_statements.py",
            c"_rk_statements",
        )?;
        load_module(
            py,
            include_str!("python/_rk_revertable.py"),
            c"_rk_revertable.py",
            c"_rk_revertable",
        )?;
        load_module(
            py,
            include_str!("python/_rk_rollback.py"),
            c"_rk_rollback.py",
            c"_rk_rollback",
        )?;
        load_module(
            py,
            include_str!("python/_rk_callbacks.py"),
            c"_rk_callbacks.py",
            c"_rk_callbacks",
        )?;
        load_module(py, include_str!("python/_rk_sound.py"), c"_rk_sound.py", c"_rk_sound")?;
        load_module(py, include_str!("python/_rk_stage.py"), c"_rk_stage.py", c"_rk_stage")?;
        load_module(py, include_str!("python/_rk_style.py"), c"_rk_style.py", c"_rk_style")?;
        load_module(py, include_str!("python/_rk_ui.py"), c"_rk_ui.py", c"_rk_ui")?;
        load_module(py, include_str!("python/_rk_atl.py"), c"_rk_atl.py", c"_rk_atl")?;
        load_module(
            py,
            include_str!("python/_rk_pictures.py"),
            c"_rk_pictures.py",
            c"_rk_pictures",
        )?;
        load_module(
            py,
            include_str!("python/_rk_window.py"),
            c"_rk_window.py",
            c"_rk_window",
        )?;
        load_module(
            py,
            include_str!("python/_rk_transition.py"),
            c"_rk_transition.py",
            c"_rk_transition",
        )?;
        load_module(py, include_str!("python/_rk_voice.py"), c"_rk_voice.py", c"_rk_voice")?;
        load_module(
            py,
            include_str!("python/_rk_screen.py"),
            c"_rk_screen.py",
            c"_rk_screen",
        )?;
        load_module(py, include_str!("python/_rk_files.py"), c"_rk_files.py", c"_rk_files")?;
        load_module(py, include_str!("python/_rk_play.py"), c"_rk_play.py", c"_rk_play")?;
        load_module(py, include_str!("python/_rk_save.py"), c"_rk_save.py", c"_rk_save")?;
        let renpy = load_module(py, include_str!("python/_rk_renpy.py"), c"renpy.py", c"renpy")?;
        load_module(py, include_str!("python/_rk_clock.py"), c"_rk_clock.py", c"_rk_clock")?;
        load_module(py, include_str!("python/_rk_place.py"), c"_rk_place.py", c"_rk_place")?;
        load_module(py, include_str!("python/_rk_hud.py"), c"_rk_hud.py", c"_rk_hud")?;
        load_module(py, include_str!("python/_rk_pick.py"), c"_rk_pick.py", c"_rk_pick")?;
        load_module(py, include_str!("python/renkatsu.py"), c"renkatsu.py", c"renkatsu")?;
        Ok(Helpers {
            rk: rk.unbind(),
            jump: renpy.getattr("JumpException")?.unbind(),
            call: renpy.getattr("CallException")?.unbind(),
            stop: renpy.getattr("_StopStory")?.unbind(),
            rollback: renpy.getattr("_RollbackRequest")?.unbind(),
            renpy: renpy.unbind(),
        })
    })
}

/// The exception that stops a story when the host asks.
pub(crate) fn stop_error(py: Python<'_>) -> PyErr {
    match helpers(py) {
        Ok(h) => match h.stop.bind(py).call0() {
            Ok(value) => PyErr::from_value(value),
            Err(e) => e,
        },
        Err(e) => e,
    }
}

/// The exception that rolls a story back one checkpoint.
pub(crate) fn rollback_error(py: Python<'_>) -> PyErr {
    match helpers(py) {
        Ok(h) => match h.rollback.bind(py).call0() {
            Ok(value) => PyErr::from_value(value),
            Err(e) => e,
        },
        Err(e) => e,
    }
}

/// Why Python code did not run to its end.
#[derive(Debug)]
pub enum PyError {
    /// An error in the code.
    Failure(PyFailure),
    /// `renpy.jump`.
    Jump(String),
    /// `renpy.call`.
    Call {
        label: String,
        args: Py<PyAny>,
        kwargs: Py<PyAny>,
        from_current: bool,
    },
    /// The host stopped the story.
    Stop,
    /// Roll back, as renpy.rollback asks.
    Rollback {
        checkpoints: i64,
        force: bool,
        greedy: bool,
    },
}

impl PyError {
    /// The error in the code, if that is what this is.
    pub fn into_failure(self) -> Option<PyFailure> {
        match self {
            PyError::Failure(f) => Some(f),
            _ => None,
        }
    }
}

impl From<PyFailure> for PyError {
    fn from(f: PyFailure) -> PyError {
        PyError::Failure(f)
    }
}

impl fmt::Display for PyError {
    fn fmt(&self, f: &mut fmt::Formatter<'_>) -> fmt::Result {
        match self {
            PyError::Failure(e) => e.fmt(f),
            PyError::Jump(l) => write!(f, "jump to {l}"),
            PyError::Call { label, .. } => write!(f, "call of {label}"),
            PyError::Stop => f.write_str("stopped"),
            PyError::Rollback { checkpoints, .. } => write!(f, "rollback of {checkpoints}"),
        }
    }
}

type CodeKey = (String, u32, &'static str, bool, String);

/// Keeps this thread's Python thread state alive while it lives.
///
/// Without it, every `Python::attach` on a thread that Python did not
/// start makes a new thread state and deletes it after, and with it the
/// thread's `threading.local` values, where `renpy` finds its story.
struct KeepThreadState {
    gstate: ffi::PyGILState_STATE,
    saved: *mut ffi::PyThreadState,
}

impl KeepThreadState {
    /// Call it without the interpreter lock.
    fn new() -> KeepThreadState {
        unsafe {
            let gstate = ffi::PyGILState_Ensure();
            // Keep the thread state, but let go of the lock.
            let saved = match gstate {
                ffi::PyGILState_STATE::PyGILState_UNLOCKED => ffi::PyEval_SaveThread(),
                _ => std::ptr::null_mut(),
            };
            KeepThreadState { gstate, saved }
        }
    }
}

impl Drop for KeepThreadState {
    fn drop(&mut self) {
        unsafe {
            if !self.saved.is_null() {
                ffi::PyEval_RestoreThread(self.saved);
            }
            ffi::PyGILState_Release(self.gstate);
        }
    }
}

/// A story's Python: its store and the code compiled for it. It belongs
/// to the thread that made it.
pub struct PyRuntime {
    store: Py<PyAny>,
    builtins: Py<PyModule>,
    cache: Mutex<HashMap<CodeKey, Py<PyAny>>>,
    // Last, so that it goes after the fields above.
    _thread: KeepThreadState,
}

impl PyRuntime {
    /// Starts Python if it has not started, and makes a new `store` for a
    /// story on this thread: `renpy` functions called on this thread use
    /// it. Only the newest runtime's store is `sys.modules["store"]`.
    pub fn new() -> Result<PyRuntime, String> {
        start()?;
        let thread = KeepThreadState::new();
        let (store, builtins) = Python::attach(|py| -> PyResult<_> {
            let h = helpers(py)?;
            let store = h.rk.bind(py).getattr("new_store")?.call1(("store",))?;
            h.renpy.bind(py).getattr("_start")?.call1((&store,))?;
            Ok((store.unbind(), py.import("builtins")?.unbind()))
        })
        .map_err(|e| format!("Python's helpers did not load: {e}"))?;
        // Made here, without the lock, so that `thread` is never dropped
        // while PyO3 holds it.
        Ok(PyRuntime {
            store,
            builtins,
            cache: Mutex::new(HashMap::new()),
            _thread: thread,
        })
    }

    /// What Python can not read in some code, which is not run.
    pub(crate) fn slip(&self, source: &str, mode: &'static str, hide: bool) -> Option<Slip> {
        Python::attach(|py| {
            let e = self.compile(py, source, "script", 1, mode, hide).err()?;
            let value = e.value(py);
            let number = |name: &str| value.getattr(name).ok()?.extract::<usize>().ok();
            let message = value.getattr("msg").ok().and_then(|m| m.extract().ok());
            Some(Slip {
                line: number("lineno").unwrap_or(1),
                column: number("offset").unwrap_or(1),
                end: number("end_lineno").zip(number("end_offset")),
                message: message.unwrap_or_else(|| e.to_string()),
            })
        })
    }

    /// Compiles code that starts on `line` of `file`; `mode` is "exec" or
    /// "eval".
    pub(crate) fn compile<'py>(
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
        let code = helpers(py)?
            .rk
            .bind(py)
            .getattr("compile_code")?
            .call1((source, file, line, mode, hide))?;
        self.cache.lock().unwrap().insert(key, code.clone().unbind());
        Ok(code)
    }

    /// The store named `name` (`store` or `store.x`), made if needed.
    pub(crate) fn namespace<'py>(&self, py: Python<'py>, name: &str) -> PyResult<Bound<'py, PyAny>> {
        let store = self.store.bind(py);
        if name == "store" {
            return Ok(store.clone());
        }
        helpers(py)?.renpy.bind(py).getattr("_namespace")?.call1((store, name))
    }

    /// The `renpy` module.
    pub(crate) fn renpy<'py>(&self, py: Python<'py>) -> PyResult<Bound<'py, PyModule>> {
        Ok(helpers(py)?.renpy.bind(py).clone())
    }

    /// Turns a Python exception into a PyError, placed at `file`, `line`
    /// unless a script frame says otherwise.
    pub(crate) fn error(&self, py: Python<'_>, error: PyErr, file: &str, line: u32) -> PyError {
        let Ok(h) = helpers(py) else {
            return PyError::Failure(self.failure(py, error, file, line));
        };
        let value = error.value(py);
        if error.is_instance(py, h.stop.bind(py)) {
            return PyError::Stop;
        }
        if error.is_instance(py, h.rollback.bind(py)) {
            let get = || -> PyResult<PyError> {
                Ok(PyError::Rollback {
                    checkpoints: value.getattr("checkpoints")?.extract()?,
                    force: value.getattr("force")?.is_truthy()?,
                    greedy: value.getattr("greedy")?.is_truthy()?,
                })
            };
            if let Ok(rollback) = get() {
                return rollback;
            }
        }
        if error.is_instance(py, h.jump.bind(py)) {
            let label = value
                .getattr("args")
                .and_then(|a| a.get_item(0))
                .and_then(|l| l.extract::<String>());
            if let Ok(label) = label {
                return PyError::Jump(label);
            }
        }
        if error.is_instance(py, h.call.bind(py)) {
            let get = || -> PyResult<PyError> {
                Ok(PyError::Call {
                    label: value.getattr("label")?.extract()?,
                    args: value.getattr("args_")?.unbind(),
                    kwargs: value.getattr("kwargs")?.unbind(),
                    from_current: value.getattr("from_current")?.is_truthy()?,
                })
            };
            if let Ok(call) = get() {
                return call;
            }
        }
        PyError::Failure(self.failure(py, error, file, line))
    }

    fn failure(&self, py: Python<'_>, error: PyErr, file: &str, line: u32) -> PyFailure {
        let described = helpers(py)
            .and_then(|h| h.rk.bind(py).getattr("describe"))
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

    /// Runs `f` with the interpreter lock, turning a Python exception into
    /// a PyError placed at `file`, `line`.
    pub fn with<R>(&self, file: &str, line: u32, f: impl FnOnce(Python<'_>) -> PyResult<R>) -> Result<R, PyError> {
        Python::attach(|py| f(py).map_err(|e| self.error(py, e, file, line)))
    }

    /// Runs a `$` line or a `python:` block in the store named `store`.
    pub fn exec(&self, code: &PyCode, hide: bool, store: &str) -> Result<(), PyError> {
        self.with(&code.file, code.line, |py| {
            let compiled = self.compile(py, &code.source, &code.file, code.line, "exec", hide)?;
            let globals = self.namespace(py, store)?.getattr("__dict__")?;
            self.builtins.bind(py).getattr("exec")?.call1((compiled, globals))?;
            Ok(())
        })
    }

    /// Runs Python code from text, as at the start of a file.
    pub fn exec_source(&self, source: &str, file: &str, line: u32) -> Result<(), PyError> {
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
    pub(crate) fn eval_in<'py>(&self, py: Python<'py>, expr: &PyExpr) -> PyResult<Bound<'py, PyAny>> {
        let compiled = self.compile(py, &expr.text, &expr.file, expr.line, "eval", false)?;
        let globals = self.store.bind(py).getattr("__dict__")?;
        self.builtins.bind(py).getattr("eval")?.call1((compiled, globals))
    }

    /// The value of an expression, in the store, where the names of
    /// `beside`, another store, come first.
    pub(crate) fn eval_beside<'py>(
        &self,
        py: Python<'py>,
        expr: &PyExpr,
        beside: &Bound<'py, PyAny>,
    ) -> PyResult<Bound<'py, PyAny>> {
        let compiled = self.compile(py, &expr.text, &expr.file, expr.line, "eval", false)?;
        let globals = self.store.bind(py).getattr("__dict__")?;
        let locals = beside.getattr("__dict__")?;
        self.builtins
            .bind(py)
            .getattr("eval")?
            .call1((compiled, globals, locals))
    }

    /// The value of an expression, in the store.
    pub fn eval(&self, expr: &PyExpr) -> Result<Py<PyAny>, PyError> {
        self.with(&expr.file, expr.line, |py| self.eval_in(py, expr).map(Bound::unbind))
    }

    /// Whether a condition is true, as Python's `bool()` says.
    pub fn eval_bool(&self, expr: &PyExpr) -> Result<bool, PyError> {
        self.with(&expr.file, expr.line, |py| self.eval_in(py, expr)?.is_truthy())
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
        match self.with("<repr>", 1, |py| Ok(self.eval_in(py, &expr)?.repr()?.to_string())) {
            Ok(r) => r,
            Err(e) => e
                .into_failure()
                .map(|f| f.message)
                .unwrap_or_else(|| "control exception".into()),
        }
    }
}
