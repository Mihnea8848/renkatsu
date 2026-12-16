// Copyright (c) 2026 Mihnea Gîrbăcică (Mihnea8848)
// SPDX-License-Identifier: LicenseRef-PolyForm-Shield-1.0.0
//
// BepInEx 6 (IL2CPP) plugin for AiComi. It saves pictures of the scene that
// is on screen and a JSON file describing the camera, lights, ambient probe,
// post-processing volumes and the characters' skin values. Renkatsu uses
// these as the reference when checking its AiComi-derived look.
//
// Ctrl+Shift+F9   one capture of what the main camera sees now
// Ctrl+Shift+F10  works through UserData/renkatsu/cases.txt
// Output goes to UserData/renkatsu/out/.
//
// A list line is a card path (relative paths start at UserData/chara/female,
// "-" keeps the character that is there), then fields separated by "|".
// The card, pose and face fields only work in the character maker.
//   name=side             file name; the line number without it
//   cam=x,y,z:x,y,z[:fov] camera place, the point it looks at, field of view
//   light=x,y,z[:power]   direction the key light shines in, its intensity
//   pose=3[:0.5]          number in the maker's pose list, held at this time
//   face=2,5,1            eyebrow, eye and mouth patterns
//   res=1800x2800         picture size (900x1400 without it)
//   settle=90             frames to wait before the picture (60 without it)
//   bg=0.5,0.5,0.5        clear to this colour instead of the scene's own
//   ui                    keep layer 5 (the maker's backdrop picture and UI)
//
// Output: <name>.main.game.png    as the game draws it
//         <name>.main.nopost.png  URP post-processing off
//         <name>.main.plain.png   also the renderer features off (SSAO,
//                                 Beautify)
//         <name>.json

using System;
using System.Collections.Generic;
using System.Globalization;
using System.IO;
using System.Text;
using BepInEx;
using BepInEx.Logging;
using BepInEx.Unity.IL2CPP;
using Character;
using CharacterCreation;
using ILLGAMES.Unity.Component;
using UnityEngine;
using UnityEngine.Rendering;
using UnityEngine.Rendering.Universal;
using UnityEngine.SceneManagement;
using Il2CppType = Il2CppSystem.Type;
using Il2CppFlags = Il2CppSystem.Reflection.BindingFlags;

namespace Renkatsu
{
    // Carries Renkatsu's own version (Cargo.toml), not a separate number.
    [BepInPlugin("renkatsu.aicomicapture", "Renkatsu AiComi capture", "0.4.2")]
    [BepInProcess("Aicomi")]
    public class AicomiCapture : BasePlugin
    {
        internal static ManualLogSource Logger;

        public override void Load()
        {
            Logger = Log;
            AddComponent<Runner>();
        }
    }

    internal class Case
    {
        public string Card, Name;
        public bool HasCam, HasLight, HasBg, KeepUi;
        public Vector3 Eye, Target, LightDir, Bg;
        public float Fov = -1f, LightPower = -1f, Time;
        public int Pose = -1, Width = 900, Height = 1400, Settle = 60;
        public int[] Face;

        public static Case Parse(string line, string fallbackName)
        {
            string[] parts = line.Split('|');
            Case c = new Case { Name = fallbackName, Card = parts[0].Trim() == "-" ? null : parts[0].Trim() };
            for (int i = 1; i < parts.Length; i++)
            {
                string[] kv = parts[i].Trim().Split(new[] { '=' }, 2);
                string v = kv.Length > 1 ? kv[1] : "";
                string[] seg = v.Split(':');
                switch (kv[0])
                {
                    case "name": c.Name = v; break;
                    case "ui": c.KeepUi = true; break;
                    case "bg": c.HasBg = true; c.Bg = Vec(v); break;
                    case "settle": c.Settle = int.Parse(v); break;
                    case "res": c.Width = int.Parse(v.Split('x')[0]); c.Height = int.Parse(v.Split('x')[1]); break;
                    case "face": c.Face = Array.ConvertAll(v.Split(','), int.Parse); break;
                    case "pose": c.Pose = int.Parse(seg[0]); c.Time = seg.Length > 1 ? Num(seg[1]) : 0f; break;
                    case "cam": c.HasCam = true; c.Eye = Vec(seg[0]); c.Target = Vec(seg[1]); c.Fov = seg.Length > 2 ? Num(seg[2]) : -1f; break;
                    case "light": c.HasLight = true; c.LightDir = Vec(seg[0]); c.LightPower = seg.Length > 1 ? Num(seg[1]) : -1f; break;
                }
            }
            return c;
        }

        private static float Num(string s) { return float.Parse(s, CultureInfo.InvariantCulture); }
        private static Vector3 Vec(string s) { string[] p = s.Split(','); return new Vector3(Num(p[0]), Num(p[1]), Num(p[2])); }
    }

    public class Runner : MonoBehaviour
    {
        private const int UiLayer = 5, CharaLayer = 10;
        private static readonly Queue<Case> queue = new Queue<Case>();
        private static Case current;
        private static int wait;

        public Runner(IntPtr pointer) : base(pointer) { }

        private static string Root { get { return Path.Combine(Path.GetDirectoryName(Application.dataPath), "UserData", "renkatsu"); } }

        private void Update()
        {
            if (current == null && queue.Count == 0 && Input.GetKey(KeyCode.LeftControl) && Input.GetKey(KeyCode.LeftShift))
            {
                if (Input.GetKeyDown(KeyCode.F9))
                {
                    Case seen = Case.Parse("-", "seen-" + DateTime.Now.ToString("yyyyMMdd-HHmmss"));
                    seen.Settle = 0;
                    queue.Enqueue(seen);
                }
                string list = Path.Combine(Root, "cases.txt");
                if (Input.GetKeyDown(KeyCode.F10) && File.Exists(list))
                {
                    int n = 0;
                    foreach (string line in File.ReadAllLines(list))
                    {
                        if (line.Trim().Length > 0 && !line.StartsWith("#")) queue.Enqueue(Case.Parse(line, "case" + (n++).ToString("00")));
                    }
                }
            }
            try
            {
                if (current == null && queue.Count > 0)
                {
                    current = queue.Dequeue();
                    wait = current.Settle;
                    Prepare(current);
                }
                else if (current != null && --wait <= 0)
                {
                    Case c = current;
                    current = null;
                    Shoot(c);
                }
            }
            catch (Exception ex)
            {
                current = null;
                AicomiCapture.Logger.LogError("capture failed: " + ex);
            }
        }

        // The maker's own calls: load the card into its character, hold a
        // pose of its list, set the face.
        private static void Prepare(Case c)
        {
            HumanCustom maker = SingletonInitializer<HumanCustom>._instance;
            Human human = maker != null ? maker.Human : null;
            if (human == null) return;
            if (c.Card != null)
            {
                string path = Path.IsPathRooted(c.Card) ? c.Card : Path.Combine(Path.GetDirectoryName(Application.dataPath), "UserData", "chara", "female", c.Card);
                if (!human.data.LoadFileLimited(path, HumanData.LoadLimited.Flags.All))
                {
                    AicomiCapture.Logger.LogWarning("card not loaded: " + path);
                }
                human.Reload();
            }
            if (c.Pose >= 0)
            {
                maker.LoadPlayAnimation(c.Pose, new Il2CppSystem.Nullable<float>(c.Time));
                maker.IsAnimePause = true;
            }
            if (c.Face != null && c.Face.Length == 3)
            {
                human.face.ChangeEyesBlinkFlag(false);
                human.face.ChangeEyebrowPtn(c.Face[0], false);
                human.face.ChangeEyesPtn(c.Face[1], false);
                human.face.ChangeMouthPtn(c.Face[2], false);
            }
        }

        // The directional light that reaches the characters' layer: the
        // scene's sun if it does, else the strongest.
        private static Light KeyLight()
        {
            Light best = null;
            foreach (Light l in FindObjectsOfType<Light>())
            {
                if (!l.isActiveAndEnabled || l.type != LightType.Directional || (l.cullingMask & (1 << CharaLayer)) == 0) continue;
                if (l == RenderSettings.sun) return l;
                if (best == null || l.intensity > best.intensity) best = l;
            }
            return best;
        }

        private static void Shoot(Case c)
        {
            HumanCustom maker = SingletonInitializer<HumanCustom>._instance;
            Camera cam = maker != null && maker.MainCamera != null ? maker.MainCamera : Camera.main;
            if (cam == null) { AicomiCapture.Logger.LogWarning("no main camera"); return; }
            string dir = Path.Combine(Root, "out");
            Directory.CreateDirectory(dir);
            string outBase = Path.Combine(dir, c.Name);

            Transform t = cam.transform;
            Vector3 pos = t.position; Quaternion rot = t.rotation; float fov = cam.fieldOfView; int mask = cam.cullingMask;
            CameraClearFlags clear = cam.clearFlags; Color background = cam.backgroundColor;
            Light key = KeyLight();
            Quaternion keyRot = key != null ? key.transform.rotation : Quaternion.identity;
            float keyPower = key != null ? key.intensity : 0f;
            UniversalAdditionalCameraData data = cam.GetUniversalAdditionalCameraData();
            bool post = data.renderPostProcessing;
            List<ScriptableRendererFeature> off = new List<ScriptableRendererFeature>();
            try
            {
                // Everything is set and drawn inside this one call, so the
                // game's own camera scripts cannot move it back in between.
                if (c.HasCam) { t.position = c.Eye; t.LookAt(c.Target); if (c.Fov > 0f) cam.fieldOfView = c.Fov; }
                if (c.HasLight && key != null)
                {
                    key.transform.rotation = Quaternion.LookRotation(c.LightDir);
                    if (c.LightPower >= 0f) key.intensity = c.LightPower;
                }
                if (!c.KeepUi) cam.cullingMask = mask & ~(1 << UiLayer);
                if (c.HasBg) { cam.clearFlags = CameraClearFlags.SolidColor; cam.backgroundColor = new Color(c.Bg.x, c.Bg.y, c.Bg.z, 1f); }
                int msaa = Mathf.Max(1, UniversalRenderPipeline.asset.msaaSampleCount);

                Render(cam, c, msaa, outBase + ".main.game.png");
                // Written here: the shader globals and the volume stack are
                // the ones of the picture just drawn.
                File.WriteAllText(outBase + ".json", Describe(cam, data, c, key, msaa), new UTF8Encoding(false));
                data.renderPostProcessing = false;
                Render(cam, c, msaa, outBase + ".main.nopost.png");
                foreach (ScriptableRendererFeature f in data.scriptableRenderer.rendererFeatures)
                {
                    if (f != null && f.isActive) { f.SetActive(false); off.Add(f); }
                }
                Render(cam, c, msaa, outBase + ".main.plain.png");
                AicomiCapture.Logger.LogMessage("captured " + c.Name);
            }
            finally
            {
                foreach (ScriptableRendererFeature f in off) f.SetActive(true);
                data.renderPostProcessing = post;
                cam.clearFlags = clear; cam.backgroundColor = background;
                cam.cullingMask = mask; cam.fieldOfView = fov; t.position = pos; t.rotation = rot;
                if (key != null) { key.transform.rotation = keyRot; key.intensity = keyPower; }
            }
        }

        private static void Render(Camera cam, Case c, int msaa, string path)
        {
            RenderTexture rt = RenderTexture.GetTemporary(c.Width, c.Height, 24, RenderTextureFormat.ARGB32, RenderTextureReadWrite.sRGB, msaa);
            Texture2D tex = new Texture2D(c.Width, c.Height, TextureFormat.RGB24, false);
            RenderTexture oldTarget = cam.targetTexture, oldActive = RenderTexture.active;
            try
            {
                cam.targetTexture = rt;
                cam.Render();
                RenderTexture.active = rt;
                tex.ReadPixels(new Rect(0, 0, c.Width, c.Height), 0, 0, false);
                File.WriteAllBytes(path, ImageConversion.EncodeToPNG(tex));
            }
            finally
            {
                cam.targetTexture = oldTarget;
                cam.ResetAspect();
                RenderTexture.active = oldActive;
                RenderTexture.ReleaseTemporary(rt);
                Destroy(tex);
            }
        }

        // The top-level names match tools/reference-capture where the meaning
        // is the same (card, size, camera, views, lights, globals).
        private static string Describe(Camera cam, UniversalAdditionalCameraData data, Case c, Light key, int msaa)
        {
            StringBuilder s = new StringBuilder("{\n");
            UniversalRenderPipelineAsset asset = UniversalRenderPipeline.asset;
            s.Append("\"game\": \"aicomi\", \"scene\": ").Append(Str(SceneManager.GetActiveScene().name));
            s.Append(", \"unity\": ").Append(Str(Application.unityVersion)).Append(",\n");
            s.Append("\"card\": ").Append(Str(c.Card ?? "")).Append(", \"size\": [").Append(c.Width).Append(", ").Append(c.Height).Append("],\n");
            s.Append("\"camera\": {\"name\": ").Append(Str(cam.name)).Append(", \"fov\": ").Append(F(cam.fieldOfView));
            s.Append(", \"aspect\": ").Append(F((float)c.Width / c.Height));
            s.Append(", \"near\": ").Append(F(cam.nearClipPlane)).Append(", \"far\": ").Append(F(cam.farClipPlane));
            s.Append(", \"hdr\": ").Append(B(cam.allowHDR)).Append(", \"background\": ").Append(C(cam.backgroundColor));
            s.Append(", \"clear\": ").Append(Str(cam.clearFlags.ToString())).Append(", \"culling_mask\": ").Append(cam.cullingMask);
            s.Append(", \"post_processing\": ").Append(B(data.renderPostProcessing));
            s.Append(", \"antialiasing\": ").Append(Str(data.antialiasing.ToString()));
            s.Append(", \"volume_mask\": ").Append(data.volumeLayerMask.value).Append("},\n");
            s.Append("\"views\": [{\"name\": \"main\", \"position\": ").Append(V(cam.transform.position));
            s.Append(", \"rotation\": ").Append(Q(cam.transform.rotation)).Append(", \"fov\": ").Append(F(cam.fieldOfView)).Append("}],\n");
            s.Append("\"urp\": {\"msaa\": ").Append(msaa).Append(", \"render_scale\": ").Append(F(asset.renderScale));
            s.Append(", \"hdr\": ").Append(B(asset.supportsHDR)).Append(", \"grading\": ").Append(Str(asset.colorGradingMode.ToString()));
            s.Append(", \"lut_size\": ").Append(asset.colorGradingLutSize).Append(", \"shadow_distance\": ").Append(F(asset.shadowDistance));
            s.Append(", \"shadow_resolution\": ").Append(asset.mainLightShadowmapResolution).Append(", \"cascades\": ").Append(asset.shadowCascadeCount);
            s.Append(", \"soft_shadows\": ").Append(B(asset.supportsSoftShadows)).Append(", \"features\": [");
            bool first = true;
            foreach (ScriptableRendererFeature f in data.scriptableRenderer.rendererFeatures)
            {
                if (f == null) continue;
                s.Append(first ? "" : ", ").Append("{\"name\": ").Append(Str(f.name)).Append(", \"type\": ").Append(Str(f.GetIl2CppType().Name));
                s.Append(", \"active\": ").Append(B(f.isActive)).Append("}");
                first = false;
            }
            s.Append("]},\n\"lights\": [");
            first = true;
            foreach (Light l in FindObjectsOfType<Light>())
            {
                if (!l.isActiveAndEnabled) continue;
                s.Append(first ? "\n" : ",\n").Append("{\"name\": ").Append(Str(l.name)).Append(", \"type\": ").Append(Str(l.type.ToString()));
                s.Append(", \"key\": ").Append(B(l == key)).Append(", \"color\": ").Append(C(l.color)).Append(", \"intensity\": ").Append(F(l.intensity));
                s.Append(", \"direction\": ").Append(V(l.transform.forward)).Append(", \"position\": ").Append(V(l.transform.position));
                s.Append(", \"shadows\": ").Append(Str(l.shadows.ToString())).Append(", \"shadow_strength\": ").Append(F(l.shadowStrength));
                s.Append(", \"culling_mask\": ").Append(l.cullingMask).Append(", \"range\": ").Append(F(l.range));
                s.Append(", \"parent\": ").Append(Str(l.transform.parent != null ? l.transform.parent.name : "")).Append("}");
                first = false;
            }
            s.Append("],\n\"globals\": {");
            // What URP handed the shaders for the picture just drawn.
            s.Append("\"_MainLightPosition\": ").Append(V4(Shader.GetGlobalVector("_MainLightPosition")));
            s.Append(", \"_MainLightColor\": ").Append(V4(Shader.GetGlobalVector("_MainLightColor")));
            s.Append(", \"_MainLightShadowParams\": ").Append(V4(Shader.GetGlobalVector("_MainLightShadowParams")));
            s.Append(", \"_GlossyEnvironmentColor\": ").Append(V4(Shader.GetGlobalVector("_GlossyEnvironmentColor")));
            s.Append(", \"_Shadow_power\": ").Append(F(Shader.GetGlobalFloat("_Shadow_power")));
            Texture lamp = Shader.GetGlobalTexture("_Lamp");
            s.Append(", \"_Lamp\": ").Append(Str(lamp != null ? lamp.name : ""));
            s.Append(", \"ambient_mode\": ").Append(Str(RenderSettings.ambientMode.ToString()));
            s.Append(", \"ambient_light\": ").Append(C(RenderSettings.ambientLight)).Append(", \"ambient_intensity\": ").Append(F(RenderSettings.ambientIntensity));
            s.Append(", \"ambient_sky\": ").Append(C(RenderSettings.ambientSkyColor)).Append(", \"ambient_equator\": ").Append(C(RenderSettings.ambientEquatorColor));
            s.Append(", \"ambient_ground\": ").Append(C(RenderSettings.ambientGroundColor));
            s.Append(", \"ambient_probe\": ").Append(Probe(RenderSettings.ambientProbe));
            s.Append(", \"reflection_intensity\": ").Append(F(RenderSettings.reflectionIntensity));
            s.Append(", \"skybox\": ").Append(Str(RenderSettings.skybox != null ? RenderSettings.skybox.name : ""));
            s.Append(", \"sun\": ").Append(Str(RenderSettings.sun != null ? RenderSettings.sun.name : ""));
            s.Append(", \"fog\": ").Append(B(RenderSettings.fog)).Append(", \"fog_color\": ").Append(C(RenderSettings.fogColor));
            s.Append(", \"fog_density\": ").Append(F(RenderSettings.fogDensity)).Append("},\n");

            // The volumes in the scene, then the blend the camera really got.
            s.Append("\"volumes\": [");
            first = true;
            foreach (Volume v in FindObjectsOfType<Volume>())
            {
                if (!v.isActiveAndEnabled || v.profileRef == null) continue;
                s.Append(first ? "\n" : ",\n").Append("{\"name\": ").Append(Str(v.name)).Append(", \"profile\": ").Append(Str(v.profileRef.name));
                s.Append(", \"global\": ").Append(B(v.isGlobal)).Append(", \"priority\": ").Append(F(v.priority)).Append(", \"weight\": ").Append(F(v.weight));
                s.Append(", \"layer\": ").Append(v.gameObject.layer).Append(", \"components\": [");
                bool firstComponent = true;
                foreach (VolumeComponent component in v.profileRef.components)
                {
                    s.Append(firstComponent ? "" : ", ").Append(Component(component, true));
                    firstComponent = false;
                }
                s.Append("]}");
                first = false;
            }
            s.Append("],\n\"volume_stack\": [");
            VolumeManager.instance.Update(data.volumeTrigger != null ? data.volumeTrigger : cam.transform, data.volumeLayerMask);
            var stack = VolumeManager.instance.stack.components.GetEnumerator();
            first = true;
            while (stack.MoveNext())
            {
                s.Append(first ? "\n" : ",\n").Append(Component(stack.Current.Value, false));
                first = false;
            }
            s.Append("],\n\"characters\": [");
            for (int i = 0; i < Human._list.Count; i++)
            {
                s.Append(i == 0 ? "\n" : ",\n").Append(Character(Human._list[i]));
            }
            s.Append("]\n}\n");
            return s.ToString();
        }

        // One volume component with its parameters by field name. Only the
        // overridden ones when `overridden` is set.
        private static string Component(VolumeComponent component, bool overridden)
        {
            StringBuilder s = new StringBuilder();
            Il2CppType type = component.GetIl2CppType();
            s.Append("{\"type\": ").Append(Str(type.Name)).Append(", \"active\": ").Append(B(component.active)).Append(", \"params\": {");
            bool first = true;
            foreach (Il2CppSystem.Reflection.FieldInfo field in type.GetFields(Il2CppFlags.Public | Il2CppFlags.Instance))
            {
                Il2CppSystem.Object boxed = field.GetValue(component);
                VolumeParameter p = boxed != null ? boxed.TryCast<VolumeParameter>() : null;
                if (p == null || (overridden && !p.overrideState)) continue;
                s.Append(first ? "" : ", ").Append(Str(field.Name)).Append(": {\"override\": ").Append(B(p.overrideState));
                s.Append(", \"value\": ").Append(Value(p)).Append("}");
                first = false;
            }
            return s.Append("}}").ToString();
        }

        // Numbers with full precision for the common kinds; the game's own
        // text for the rest (enum names, textures, curves).
        private static string Value(VolumeParameter p)
        {
            string kind = "";
            for (Il2CppType t = p.GetIl2CppType(); t != null; t = t.BaseType)
            {
                if (t.IsGenericType && t.Name.StartsWith("VolumeParameter")) { kind = t.GetGenericArguments()[0].FullName; break; }
            }
            try
            {
                switch (kind)
                {
                    case "System.Single": return F(p.GetValue<float>());
                    case "System.Int32": return p.GetValue<int>().ToString(CultureInfo.InvariantCulture);
                    case "System.Boolean": return B(p.GetValue<bool>());
                    case "UnityEngine.Color": return C(p.GetValue<Color>());
                    case "UnityEngine.Vector2": Vector2 v2 = p.GetValue<Vector2>(); return "[" + F(v2.x) + ", " + F(v2.y) + "]";
                    case "UnityEngine.Vector3": return V(p.GetValue<Vector3>());
                    case "UnityEngine.Vector4": return V4(p.GetValue<Vector4>());
                }
            }
            catch (Exception) { }
            string text = p.ToString() ?? "";
            int cut = text.LastIndexOf(" (", StringComparison.Ordinal);
            return Str(cut > 0 ? text.Substring(0, cut) : text);
        }

        private static string Character(Human h)
        {
            StringBuilder s = new StringBuilder();
            HumanData d = h.data;
            HumanDataBody body = d.Custom.Body;
            s.Append("{\"file\": ").Append(Str(d.CharaFileName ?? "")).Append(", \"tag\": ").Append(Str(d.Tag ?? ""));
            s.Append(", \"position\": ").Append(V(h.transform.position)).Append(", \"rotation\": ").Append(Q(h.transform.rotation));
            s.Append(", \"ramp_id\": ").Append(d.Graphic.RampID).Append(", \"shadow_depth\": ").Append(F(d.Graphic.ShadowDepth));
            s.Append(", \"line_width\": ").Append(F(d.Graphic.LineWidth));
            s.Append(", \"skin_main_color\": ").Append(C(body.skinMainColor)).Append(", \"skin_shadow_color\": ").Append(C(body.skinShadowColor));
            s.Append(", \"skin_highlight_color\": ").Append(C(body.skinHighlightColor)).Append(", \"skin_detail_colors\": [");
            for (int i = 0; i < body.skinDetailColors.Length; i++) s.Append(i == 0 ? "" : ", ").Append(C(body.skinDetailColors[i]));
            s.Append("], \"eyebrow_pattern\": ").Append(h.face.GetEyebrowPtn()).Append(", \"eyes_pattern\": ").Append(h.face.GetEyesPtn());
            s.Append(", \"mouth_pattern\": ").Append(h.face.GetMouthPtn()).Append(", \"eyes_open_max\": ").Append(F(h.face.GetEyesOpenMax()));
            Renderer r = h.body.rendBody;
            if (r != null)
            {
                // The probe the body's shader reads: the scene's light probes
                // at its place when it uses them, else the ambient probe.
                SphericalHarmonicsL2 sh;
                LightProbes.GetInterpolatedProbe(r.bounds.center, r, out sh);
                Material m = r.sharedMaterial;
                s.Append(", \"body\": {\"layer\": ").Append(r.gameObject.layer).Append(", \"probe_usage\": ").Append(Str(r.lightProbeUsage.ToString()));
                s.Append(", \"probe\": ").Append(Probe(sh)).Append(", \"shader\": ").Append(Str(m != null && m.shader != null ? m.shader.name : ""));
                if (m != null && m.HasProperty("_Shadow_color")) s.Append(", \"_Shadow_color\": ").Append(C(m.GetColor("_Shadow_color")));
                s.Append("}");
            }
            return s.Append("}").ToString();
        }

        private static string Probe(SphericalHarmonicsL2 probe)
        {
            StringBuilder s = new StringBuilder("[");
            for (int ch = 0; ch < 3; ch++)
                for (int k = 0; k < 9; k++)
                    s.Append(ch + k > 0 ? ", " : "").Append(F(probe[ch, k]));
            return s.Append("]").ToString();
        }

        private static string F(float f) { return float.IsNaN(f) || float.IsInfinity(f) ? "0" : f.ToString("R", CultureInfo.InvariantCulture); }
        private static string B(bool b) { return b ? "true" : "false"; }
        private static string V(Vector3 v) { return "[" + F(v.x) + ", " + F(v.y) + ", " + F(v.z) + "]"; }
        private static string V4(Vector4 v) { return "[" + F(v.x) + ", " + F(v.y) + ", " + F(v.z) + ", " + F(v.w) + "]"; }
        private static string Q(Quaternion q) { return "[" + F(q.x) + ", " + F(q.y) + ", " + F(q.z) + ", " + F(q.w) + "]"; }
        private static string C(Color c) { return "[" + F(c.r) + ", " + F(c.g) + ", " + F(c.b) + ", " + F(c.a) + "]"; }
        private static string Str(string v) { return "\"" + (v ?? "").Replace("\\", "\\\\").Replace("\"", "\\\"").Replace("\n", " ") + "\""; }
    }
}
