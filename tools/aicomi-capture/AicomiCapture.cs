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
// With the environment variable RENKATSU_CAPTURE=1 the plugin runs by itself
// (tools/aicomi-capture/run-hidden.sh sets it): from the title it opens the
// female character maker, waits for the character, works through cases.txt
// (or the maker's default character from the views in DefaultCases when
// there is no list), writes out/done.txt ("ok" or the errors) and quits the game.
// RENKATSU_CAPTURE_TIMEOUT (seconds, 480 without it) ends a stuck run.
// Without the variable nothing of this happens.
// Test switches: RENKATSU_CAPTURE_TWICE=1 draws every picture a second time
// in the same frame (<name>.twice.png); RENKATSU_CAPTURE_LIST=1 logs the
// character's components once.
//
// Repeatability (2026-12-16): the held pose never fully stops; two live
// pictures differ by hundredths of a pixel at every edge. With freeze, later
// pictures without post-processing match exactly; with it they still differ
// by one level on a few percent of the character's pixels (not the backdrop).
//
// A list line is a card path (relative paths start at UserData/chara/female,
// "-" keeps the maker's character), then fields separated by "|". The option
// names and file names follow tools/reference-capture (CharaStudio), so
// rk reference reads both. Card, pose, face and look need the maker.
//   name=legs             added to the file names: <card>.legs ("maker" is
//                         the card name for "-")
//   view=body,face        pictures to take: body, face, back, side; framed
//                         on the character's drawn surfaces
//   zoom=n:bone:half[:yaw[:pitch]]  a picture named n that looks at a bone
//                         ("a+b" is the middle of two) and shows `half`
//                         units above and below it, from the front turned
//                         by yaw and pitch (degrees)
//   cam=n:x,y,z:x,y,z[:fov]  a picture named n from a place towards a point
//   fov=45                field of view of the framed pictures (view, zoom)
//                         instead of the maker's 23; the camera then
//                         stands closer, which small rooms need
//   res=1800x2800         picture size (900x1400 without it); drawn at that
//                         size, whatever the window's size
//   msaa=1                samples per pixel of the picture (8 without it)
//   light=x,y,z[:power]   the key light shines in this fixed world direction
//                         (without it the maker's own light, which turns
//                         with the camera)
//   pose=3[:0.5]          number in the maker's pose list, held at this time
//   track=240[:0.3:1.5]   once settled, let the pose play for this many
//                         frames and write the place of every bone in each
//                         (<name>.track.csv: position, rotation and scale
//                         next to the parent); then with the character
//                         swaying sideways by so many units, once in so
//                         many seconds
//   face=2,5,1            eyebrow, eye and mouth patterns; blinking and eye
//                         tremble off, eyes fully open
//   look=0,0              eye and neck look patterns; eyes and neck then
//                         aim at a fixed point 10 units in front (+z), eye
//                         micro-movements off
//   wet=1,0.5             sweat and water, 0 to 1 (Human.ChangeSweat and
//                         ChangeWet); dry without it
//   settle=90             frames to wait before the pictures (60 without it)
//   wait=4                and at least this many seconds (0 without it)
//   freeze[=K[:time]]     once settled, stop the physics and wait K frames
//                         (30 without the number); later freeze lines shoot
//                         the same stopped state without settling again, so
//                         A/B pictures differ only by what the line changes.
//                         A line without freeze lets it move again. :time
//                         also stops game time, which turns the eyes a bit.
//   bg=0.5,0.5,0.5        clear to this colour instead of the scene's own
//   ui                    keep layer 5 (the maker's backdrop picture and UI)
//   nodither              URP's dithering off: it picks a new noise pattern
//                         on every draw (one level, a few percent of pixels),
//                         so A/B pictures with post-processing differ by it
//   dump                  also writes <name>.dump.json: every renderer of the
//                         character with its materials (shader, keywords,
//                         queue, properties), Beautify's materials, the URP
//                         asset with its renderers and features, shadow and
//                         occlusion globals, reflection probes
//   shapes                also writes <name>.shapes.json: the bones at the
//                         card's slider values and at every slider on 0.5,
//                         then each body and face slider alone on 0, 0.25,
//                         0.75 and 1 (the bones that moved and the slider
//                         sources), set in the slider tables directly
//                         (ShapeInfoBase.ChangeValue, Update), 300 states
//                         with all sliders set at once, the card's values
//                         through the tables against the game's own result
//                         and, for 0 and 1, every slider through
//                         HumanBody.SetShapeBodyValue and
//                         HumanFace.SetShapeFaceValue. Also the expression
//                         controllers' pattern tables. The card's values
//                         are put back afterwards.
//   hdr                   also writes <name>.<view>.{game,nopost}.rgbah: the
//                         picture drawn into a linear half-float target, raw
//                         RGBA rows from the bottom up (not tone-clamped)
//   map=1[:Afternoon[:0]] put the maker's character on a map (id or English
//                         name, see `maps`) at a time zone (name or number
//                         of AC.User.TimeZones; Afternoon without it). The
//                         map is loaded by the game's own loader,
//                         Manager.Environment.Load, into the maker, and
//                         lit as the game lights a character in a
//                         conversation (CommunicationUI.Open and
//                         ChangeCameraStacking): the map's camera-bound
//                         character light on and tied to the capture
//                         camera (RefreshCameraLight(true, camera, true)),
//                         the map's own key light off the character
//                         (ChangeCullingMode(0)). The third part is another
//                         culling mode: 1 or -1 let the map's key light
//                         reach the character too. The maker's own light is
//                         off. The character stands at the map's entry
//                         spot when the table MapStand has one (the cafe),
//                         else at the map's origin.
//                         bg does not apply. A later line without map
//                         unloads it and restores the maker.
//   at=x,y,z[:yaw]        the character stands here, turned by yaw degrees,
//                         instead of at the origin facing +z (a map's
//                         origin can be inside furniture). Moving shakes
//                         hair and clothes: use it on the line that settles.
//   onecam                on a map: the earlier way, one camera (the
//                         maker's, with the walking camera's mask) and the
//                         map's volume, depth of field off. Without it the
//                         picture is drawn as a conversation is: through
//                         Manager.CameraStack's base camera with camera_env
//                         (the map, its own volume VP_HighADV_env with depth
//                         of field) and camera_chara (the character, the
//                         map's volume under VP_HighADV, depth of field off)
//                         stacked on it; <view>.chara.png is the character's
//                         layer alone over magenta.
//   warm=20               draws before the saved one, so Beautify's eased
//                         focus distance has arrived (20 on the stack, 0
//                         with onecam)
//   dof                   with onecam: depth of field as the map profile
//                         has it, which is what the walking camera shows
//   nodof                 on the stack: depth of field off in every volume
//   maps[=methods]        no pictures: writes out/maps.json (map ids, names,
//                         bundles, camera light per map, the time zones).
//                         =methods also writes out/methods.txt, the code
//                         address of every method of the game assembly, for
//                         reading GameAssembly.dll with a disassembler.
// The views are "body" and "face" unless the line asks for others.
// Ctrl+Shift+F9 takes one view, "seen", from where the camera is.
//
// Output: <name>.<view>.game.png    as the game draws it
//         <name>.<view>.nopost.png  URP post-processing off
//         <name>.<view>.plain.png   also the renderer features off (SSAO,
//                                   Beautify)
//         <name>.json               one file for all views of the line

using System;
using System.Collections.Generic;
using System.Globalization;
using System.IO;
using System.Runtime.InteropServices;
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
using Env = Manager.Environment;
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

    // One picture of a line: what was asked, then where the camera went.
    internal class View
    {
        public string Kind, Name, Bone;
        public float Half, Yaw, Pitch, Fov, Distance;
        public Vector3 From, To, Position, LightDir;
        public Quaternion Rotation;
        public bool Placed, HasLight;
        public Matrix4x4 WorldToCamera, Projection;
    }

    internal class Case
    {
        public string Card, Label = "", Name;
        public bool HasAt;
        public Vector3 At;
        public float AtYaw;
        public bool HasLight, HasBg, KeepUi, PoseReloaded, Freeze, FreezeTime, NoDither, Dump, Shapes, Hdr, NoDof, Dof, OneCam, Maps, Methods;
        public int Warm = -1, Track;
        public float Sway, SwayTime = 1f;
        public string Map, Zone;
        public int Cull;
        public Vector3 LightDir, Bg;
        public float LightPower = -1f, Time, Wait, WaitedSeconds, Fov;
        public int Pose = -1, Width = 900, Height = 1400, Settle = 60, WaitedFrames, Msaa = 8, FreezeFrames = 30;
        public int[] Face, Look;
        public float[] Wet = { 0f, 0f };
        public List<View> Views = new List<View>();

        public static Case Parse(string line)
        {
            string[] parts = line.Split('|');
            Case c = new Case { Card = parts[0].Trim() == "-" ? null : parts[0].Trim() };
            for (int i = 1; i < parts.Length; i++)
            {
                string[] kv = parts[i].Trim().Split(new[] { '=' }, 2);
                string v = kv.Length > 1 ? kv[1] : "";
                string[] seg = v.Split(':');
                switch (kv[0])
                {
                    case "name": c.Label = v; break;
                    case "ui": c.KeepUi = true; break;
                    case "nodither": c.NoDither = true; break;
                    case "dump": c.Dump = true; break;
                    case "shapes": c.Shapes = true; break;
                    case "hdr": c.Hdr = true; break;
                    case "nodof": c.NoDof = true; break;
                    case "dof": c.Dof = true; break;
                    case "onecam": c.OneCam = true; break;
                    case "warm": c.Warm = int.Parse(v); break;
                    case "maps": c.Maps = true; c.Methods = v == "methods"; break;
                    case "map":
                        c.Map = seg[0].Trim(); c.Zone = seg.Length > 1 && seg[1].Trim().Length > 0 ? seg[1].Trim() : null;
                        c.Cull = seg.Length > 2 ? int.Parse(seg[2], CultureInfo.InvariantCulture) : 0;
                        break;
                    case "bg": c.HasBg = true; c.Bg = Vec(v); break;
                    case "settle": c.Settle = int.Parse(v); break;
                    case "freeze":
                        c.Freeze = true;
                        if (seg[0].Length > 0) c.FreezeFrames = int.Parse(seg[0]);
                        c.FreezeTime = seg.Length > 1 && seg[1] == "time";
                        break;
                    case "wait": c.Wait = Num(v); break;
                    case "msaa": c.Msaa = int.Parse(v); break;
                    case "fov": c.Fov = Num(v); break;
                    case "at": c.HasAt = true; c.At = Vec(seg[0]); c.AtYaw = seg.Length > 1 ? Num(seg[1]) : 0f; break;
                    case "res": c.Width = int.Parse(v.Split('x')[0]); c.Height = int.Parse(v.Split('x')[1]); break;
                    case "face": c.Face = Array.ConvertAll(v.Split(','), int.Parse); break;
                    case "wet": c.Wet = Array.ConvertAll(v.Split(','), Num); break;
                    case "look": c.Look = Array.ConvertAll(v.Split(','), int.Parse); break;
                    case "pose": c.Pose = int.Parse(seg[0]); c.Time = seg.Length > 1 ? Num(seg[1]) : 0f; break;
                    case "track":
                        c.Track = int.Parse(seg[0]);
                        if (seg.Length > 2) { c.Sway = Num(seg[1]); c.SwayTime = Num(seg[2]); }
                        break;
                    case "light": c.HasLight = true; c.LightDir = Vec(seg[0]); c.LightPower = seg.Length > 1 ? Num(seg[1]) : -1f; break;
                    case "view":
                        foreach (string kind in v.Split(','))
                        {
                            string k = kind.Trim();
                            if (k != "body" && k != "face" && k != "back" && k != "side") throw new FormatException("unknown view " + k);
                            c.Views.Add(new View { Kind = k, Name = k });
                        }
                        break;
                    case "zoom":
                        c.Views.Add(new View
                        {
                            Kind = "zoom", Name = seg[0], Bone = seg[1], Half = Num(seg[2]),
                            Yaw = seg.Length > 3 ? Num(seg[3]) : 0f, Pitch = seg.Length > 4 ? Num(seg[4]) : 0f,
                        });
                        break;
                    case "cam":
                        c.Views.Add(new View { Kind = "cam", Name = seg[0], From = Vec(seg[1]), To = Vec(seg[2]), Fov = seg.Length > 3 ? Num(seg[3]) : 0f });
                        break;
                    default: throw new FormatException("unknown field " + kv[0]);
                }
            }
            if (c.Views.Count == 0)
            {
                c.Views.Add(new View { Kind = "body", Name = "body" });
                c.Views.Add(new View { Kind = "face", Name = "face" });
            }
            // <card>.<label>, like the CharaStudio tool.
            c.Name = (c.Card != null ? Path.GetFileNameWithoutExtension(c.Card) : "maker") + (c.Label.Length > 0 ? "." + c.Label : "");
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
        private static GameObject lookTarget;
        private static int heldPose = -1;
        private static float heldTime;
        private static int startFrame;
        private static float startTime;

        public Runner(IntPtr pointer) : base(pointer) { }

        private static string Root { get { return Path.Combine(Path.GetDirectoryName(Application.dataPath), "UserData", "renkatsu"); } }

        // The autopilot's list when there is no cases.txt: the maker's
        // default character, idle pose frozen at its first frame, base
        // expression with blinking and eye tremble off, eyes and neck
        // straight ahead, one fixed world light, mid grey backdrop, the
        // maker's field of view (23). Physics stop after settling; the
        // second line repeats the views in that stopped state, which must
        // come out the same.
        private const string Fixed = "|pose=0:0|face=0,0,0|look=0,0|light=-0.4,-0.5,-1:1|bg=0.5,0.5,0.5|freeze=30";
        private static readonly string[] DefaultCases =
        {
            "-|name=views|view=body,face,side,back|zoom=head:cf_J_Head:0.16|cam=threequarter:2.97,0.85,2.97:0,0.85,0:23|settle=120|wait=10" + Fixed,
            "-|name=again|view=body,face|zoom=head:cf_J_Head:0.16|cam=threequarter:2.97,0.85,2.97:0,0.85,0:23|settle=0" + Fixed,
        };

        // Autopilot state, only used when RENKATSU_CAPTURE=1.
        private static readonly bool autopilot = Environment.GetEnvironmentVariable("RENKATSU_CAPTURE") == "1";
        private static readonly List<string> errors = new List<string>();
        private enum Stage { Title, Maker, Cases, Finished }
        private static Stage stage = Stage.Title;
        private static float stageSince = -1f, deadline = -1f, pressedAt;
        private static int presses;

        private void Update()
        {
            if (autopilot)
            {
                try { Autopilot(); }
                catch (Exception ex) { Finish("autopilot failed in " + stage + ": " + ex.Message); }
            }
            if (!autopilot && current == null && queue.Count == 0 && Input.GetKey(KeyCode.LeftControl) && Input.GetKey(KeyCode.LeftShift))
            {
                if (Input.GetKeyDown(KeyCode.F9))
                {
                    Case seen = Case.Parse("-|name=" + DateTime.Now.ToString("yyyyMMdd-HHmmss"));
                    seen.Views.Clear();
                    seen.Views.Add(new View { Kind = "seen", Name = "seen" });
                    seen.Settle = 0;
                    queue.Enqueue(seen);
                }
                string list = Path.Combine(Root, "cases.txt");
                if (Input.GetKeyDown(KeyCode.F10) && File.Exists(list)) Enqueue(list);
            }
            try
            {
                if (current == null && queue.Count > 0)
                {
                    current = queue.Dequeue();
                    startFrame = Time.frameCount;
                    startTime = Time.realtimeSinceStartup;
                    if (!current.Freeze) Freeze(false);
                    Prepare(current);
                    if (current.Maps) current = null;
                }
                else if (current != null && pendingReady != null)
                {
                    // A map is loading or unloading: the case starts to
                    // settle once that is over.
                    bool late = Time.realtimeSinceStartup - pendingSince > 90f;
                    if (!late && !pendingReady()) return;
                    if (late) errors.Add(current.Name + ": " + pendingWhat + " did not finish in 90 s");
                    Action then = pendingThen;
                    pendingReady = null; pendingThen = null;
                    if (!late && then != null) then();
                    startFrame = Time.frameCount;
                    startTime = Time.realtimeSinceStartup;
                }
                else if (current != null && Time.frameCount - startFrame >= current.Settle && Time.realtimeSinceStartup - startTime >= current.Wait)
                {
                    Case c = current;
                    if (c.Track > 0 && Track(c)) return;
                    // freeze: stop time once the case has settled, then let
                    // the stopped controllers come to rest before the shot.
                    if (c.Freeze && !isFrozen)
                    {
                        Freeze(true, c.FreezeTime);
                        startFrame = Time.frameCount;
                        c.Settle = c.FreezeFrames;
                        c.Wait = 0f;
                        return;
                    }
                    current = null;
                    c.WaitedFrames = Time.frameCount - startFrame;
                    c.WaitedSeconds = Time.realtimeSinceStartup - startTime;
                    Shoot(c);
                }
            }
            catch (Exception ex)
            {
                current = null;
                pendingReady = null; pendingThen = null;
                AicomiCapture.Logger.LogError("capture failed: " + ex);
                errors.Add("capture failed: " + ex.Message);
            }
        }

        private static StreamWriter trackFile;
        private static readonly List<Transform> trackBones = new List<Transform>();
        private static Vector3 trackFrom;
        private static int trackFrame;

        // Writes where the frame before left every bone; false once enough
        // frames are written.
        private static bool Track(Case c)
        {
            HumanCustom maker = SingletonInitializer<HumanCustom>._instance;
            Transform root = maker.Human.transform;
            if (trackFile == null)
            {
                trackBones.Clear();
                var names = new StringBuilder("frame");
                foreach (Transform t in root.GetComponentsInChildren<Transform>(true))
                {
                    if (t != root && !t.name.StartsWith("cf_")) continue;
                    trackBones.Add(t);
                    names.Append(',').Append(t == root ? "root" : t.name);
                }
                trackFile = new StreamWriter(Path.Combine(Root, "out", c.Name + ".track.csv"), false, new UTF8Encoding(false));
                trackFile.WriteLine(names);
                trackFrom = root.localPosition;
                trackFrame = 0;
                maker.IsAnimePause = false;
                return true;
            }
            var row = new StringBuilder().Append(trackFrame);
            foreach (Transform t in trackBones)
            {
                Vector3 p = t.localPosition, s = t.localScale;
                Quaternion q = t.localRotation;
                row.Append(',').Append(string.Join(" ", F(p.x), F(p.y), F(p.z), F(q.x), F(q.y), F(q.z), F(q.w), F(s.x), F(s.y), F(s.z)));
            }
            trackFile.WriteLine(row);
            trackFrame++;
            float at = trackFrame / 60f / c.SwayTime * 2f * Mathf.PI;
            root.localPosition = trackFrom + new Vector3(c.Sway * Mathf.Sin(at), 0f, 0f);
            if (trackFrame < c.Track) return true;
            trackFile.Dispose();
            trackFile = null;
            root.localPosition = trackFrom;
            maker.IsAnimePause = true;
            c.Track = 0;
            return false;
        }

        // During the autopilot's captures every frame advances game time by
        // exactly 1/60 s (Time.captureFramerate), however long it took to
        // draw. Hair and clothes physics then come to rest in the same place
        // each time instead of jittering with the frame times.
        private static void FixedSteps(bool on)
        {
            Time.captureFramerate = on ? 60 : 0;
        }

        // Title -> maker -> cases -> quit. Each step waits until the game is
        // ready for it; the time limit covers every step.
        private void Autopilot()
        {
            float now = Time.realtimeSinceStartup;
            if (deadline < 0f)
            {
                string limit = Environment.GetEnvironmentVariable("RENKATSU_CAPTURE_TIMEOUT");
                deadline = now + (string.IsNullOrEmpty(limit) ? 480f : float.Parse(limit, CultureInfo.InvariantCulture));
                AicomiCapture.Logger.LogMessage("autopilot on");
            }
            if (stage == Stage.Finished) return;
            if (now > deadline)
            {
                Finish("timed out while in " + stage + " (scene " + SceneManager.GetActiveScene().name + ")");
                return;
            }
            switch (stage)
            {
                case Stage.Title:
                    // The title is ready once its intro animation is over;
                    // then press "character maker, female" the way its
                    // button does.
                    var title = global::AC.Scene.SceneSingleton<global::AC.Scene.TitleScene>.Instance;
                    if (title == null || !global::AC.Scene.SceneSingleton<global::AC.Scene.TitleScene>.Initialized || title.AnyPlayingAnimation())
                    {
                        stageSince = -1f;
                        return;
                    }
                    if (stageSince < 0f) stageSince = now;
                    if (now - stageSince < 3f) return;
                    AicomiCapture.Logger.LogMessage("autopilot: title ready, opening the maker");
                    title.OnButtonSelected(global::AC.Scene.TitleScene.Events.CustomFemale);
                    presses++;
                    pressedAt = now;
                    Next(Stage.Maker);
                    break;
                case Stage.Maker:
                    // Ready when the maker has its character with a body
                    // drawn, then a few more seconds for fades and loading.
                    HumanCustom maker = SingletonInitializer<HumanCustom>._instance;
                    Human human = maker != null ? maker.Human : null;
                    bool ready = human != null && human.body != null && human.body.rendBody != null && maker.MainCamera != null;
                    if (!ready)
                    {
                        stageSince = -1f;
                        // The title sometimes ignores the press; still on
                        // the title 30 s later, press again (three times).
                        if (maker == null && presses < 3 && now - pressedAt > 30f && global::AC.Scene.SceneSingleton<global::AC.Scene.TitleScene>.Instance != null)
                        {
                            AicomiCapture.Logger.LogMessage("autopilot: still on the title, pressing again");
                            Next(Stage.Title);
                        }
                        return;
                    }
                    if (stageSince < 0f) stageSince = now;
                    if (now - stageSince < 8f) return;
                    string list = Path.Combine(Root, "cases.txt");
                    if (File.Exists(list)) Enqueue(list);
                    else foreach (string line in DefaultCases) queue.Enqueue(Case.Parse(line));
                    FixGraphics(maker);
                    FixedSteps(true);
                    AicomiCapture.Logger.LogMessage("autopilot: maker ready, " + queue.Count + " cases");
                    Next(Stage.Cases);
                    break;
                case Stage.Cases:
                    if (current == null && queue.Count == 0) Finish(null);
                    break;
            }
        }

        private static void Next(Stage s) { stage = s; stageSince = -1f; }

        private static void Enqueue(string list)
        {
            foreach (string line in File.ReadAllLines(list))
            {
                if (line.Trim().Length == 0 || line.StartsWith("#")) continue;
                try { queue.Enqueue(Case.Parse(line)); }
                catch (Exception ex) { errors.Add("bad line \"" + line + "\": " + ex.Message); }
            }
        }

        // The game's own graphics settings for the autopilot's captures, set
        // in memory only (config.xml is not written) and put back before
        // quitting. Quality and anti-aliasing are left as configured and
        // recorded; depth of field is turned off because its blur depends on
        // where the camera is; the other effects are on, as in the game's
        // full look. Streaming textures are forced to full resolution.
        private static bool[] savedEffects;

        private static void FixGraphics(HumanCustom maker)
        {
            Texture.streamingTextureForceLoadAll = true;
            var g = Manager.Config.GraphicData;
            if (g == null) { errors.Add("game graphics settings not found"); return; }
            savedEffects = new[] { g.Bloom, g.DepthOfField, g.Vignette, g.SSAO, g.Fog };
            g.Bloom = true; g.DepthOfField = false; g.Vignette = true; g.SSAO = true; g.Fog = true;
            if (maker._cameraEffect != null) maker._cameraEffect.Update(g);
            else errors.Add("maker camera effects not found; game effects as configured");
        }

        private static void RestoreGraphics()
        {
            var g = Manager.Config.GraphicData;
            if (savedEffects == null || g == null) return;
            g.Bloom = savedEffects[0]; g.DepthOfField = savedEffects[1]; g.Vignette = savedEffects[2];
            g.SSAO = savedEffects[3]; g.Fog = savedEffects[4];
            savedEffects = null;
        }

        // Writes out/done.txt, then quits the game.
        private static void Finish(string error)
        {
            if (error != null) errors.Add(error);
            stage = Stage.Finished;
            FixedSteps(false);
            RestoreGraphics();
            queue.Clear();
            current = null;
            string dir = Path.Combine(Root, "out");
            Directory.CreateDirectory(dir);
            string text = errors.Count == 0 ? "ok\n" : "error\n" + string.Join("\n", errors) + "\n";
            File.WriteAllText(Path.Combine(dir, "done.txt"), text, new UTF8Encoding(false));
            AicomiCapture.Logger.LogMessage("autopilot done: " + text.Replace("\n", " "));
            Application.Quit();
        }

        // The maker's own calls: load the card into its character, hold a
        // pose of its list, set the face.
        private static void Prepare(Case c)
        {
            HumanCustom maker = SingletonInitializer<HumanCustom>._instance;
            Human human = maker != null ? maker.Human : null;
            if (human == null) { errors.Add(c.Name + ": not in the character maker"); return; }
            if (c.Maps)
            {
                string dir = Path.Combine(Root, "out");
                Directory.CreateDirectory(dir);
                File.WriteAllText(Path.Combine(dir, "maps.json"), MapList(), new UTF8Encoding(false));
                if (c.Methods) WriteMethods(Path.Combine(dir, "methods.txt"));
                AicomiCapture.Logger.LogMessage("map list written");
                return;
            }
            SetMap(c, maker);
            if (c.Map != null && !c.HasAt && MapStand(FindMap(c.Map), out Vector3 stand, out float standYaw))
            {
                c.HasAt = true;
                c.At = stand;
                c.AtYaw = standYaw;
            }
            if (c.HasAt || moved)
            {
                Vector3 place = c.HasAt ? c.At : Vector3.zero;
                Quaternion turn = Quaternion.Euler(0f, c.HasAt ? c.AtYaw : 0f, 0f);
                if (human.transform.position != place || human.transform.rotation != turn) human.transform.SetPositionAndRotation(place, turn);
                moved = c.HasAt;
            }
            if (c.Card != null)
            {
                string path = Path.IsPathRooted(c.Card) ? c.Card : Path.Combine(Path.GetDirectoryName(Application.dataPath), "UserData", "chara", "female", c.Card);
                if (!human.data.LoadFileLimited(path, HumanData.LoadLimited.Flags.All))
                {
                    AicomiCapture.Logger.LogWarning("card not loaded: " + path);
                    errors.Add(c.Name + ": card not loaded: " + path);
                }
                human.Reload();
                heldPose = -1;
            }
            // Starting the same held pose again would shake hair and clothes
            // physics up again, so a pose already held is kept.
            c.PoseReloaded = false;
            if (c.Pose >= 0 && (c.Pose != heldPose || c.Time != heldTime || !maker.IsAnimePause))
            {
                maker.LoadPlayAnimation(c.Pose, new Il2CppSystem.Nullable<float>(c.Time));
                maker.IsAnimePause = true;
                heldPose = c.Pose; heldTime = c.Time;
                c.PoseReloaded = true;
            }
            if (c.Face != null && c.Face.Length == 3)
            {
                human.face.ChangeEyesBlinkFlag(false);
                human.face.ChangeEyesShaking(false);
                human.face.ChangeEyebrowPtn(c.Face[0], false);
                human.face.ChangeEyesPtn(c.Face[1], false);
                human.face.ChangeMouthPtn(c.Face[2], false);
                human.face.ChangeEyesOpenMax(1f);
            }
            human.ChangeSweat(c.Wet[0]);
            human.ChangeWet(c.Wet[1]);
            if (c.Look != null && c.Look.Length == 2)
            {
                if (lookTarget == null)
                {
                    lookTarget = new GameObject("RenkatsuLookTarget");
                    DontDestroyOnLoad(lookTarget);
                }
                // 10 units in front of the character, at eye height.
                Vector3 ahead = new Vector3(0f, 1.4f, 10f);
                lookTarget.transform.position = c.HasAt ? c.At + Quaternion.Euler(0f, c.AtYaw, 0f) * ahead : ahead;
                human.face.ChangeLookEyesPtn(c.Look[0]);
                human.face.ChangeLookNeckPtn(c.Look[1], 1f);
                var eyes = human.face.eyeLookCtrl;
                if (eyes != null) { eyes.MicroSaccade = false; eyes.Target = lookTarget.transform; }
                var neck = human.face.neckLookCtrl;
                if (neck != null) neck.Target = lookTarget.transform;
            }
        }

        // ---- Maps. The game's own loader does the work; what the capture
        // adds is named here.
        // The culling mask of the camera that draws maps in play
        // (level8, ExploreScene "Camera": layers 0, 1, 4, 7, 10, 11, 12).
        // The maker's camera only draws layers 5, 10 and 11.
        private const int ExploreCameraMask = 7315;
        private const int DefaultZone = 2;

        // Where the character stands on a map when the line has no at=.
        // The cafe: the Spot "from" (id 1) of the gateway link_00 in
        // env/ap/000_00.unity3d, ap_003_00/root/link, where the player
        // stands after coming in (AC.Scene.Explore.ActionPointContainer
        // .GetPlayerPoint). Position and yaw are relative to the
        // container's "root" object, which sits at (-33, 0, -20): the
        // seat points under it then fall on the map's sofas.
        private static bool MapStand(int id, out Vector3 at, out float yaw)
        {
            at = Vector3.zero;
            yaw = 0f;
            if (id != 3) return false;
            at = new Vector3(-2.157f, 0f, 2.703f);
            yaw = 165.15f;
            return true;
        }

        // Depth of field in a conversation, from the Explore scene (level8):
        // camera_env (layers 4, 11, 12, volume layer 1) draws the map with
        // "Global Volume Camera env" (priority 999, VP_HighADV_env), then
        // camera_chara (layer 10, volume layer 3) draws the character with
        // "Global Volume Camera" (priority 999, VP_HighADV) over the map
        // profile. Values are the overrides of the two profiles in
        // sharedassets8.assets. Captures use one camera, so only the
        // character's side is applied.
        private const string ConversationDof =
            "{\"character_camera\": {\"camera\": \"camera_chara\", \"volume\": \"Global Volume Camera\", \"profile\": \"VP_HighADV\", \"priority\": 999, \"depth_of_field\": false, \"applied\": true}"
            + ", \"map_camera\": {\"camera\": \"camera_env\", \"volume\": \"Global Volume Camera env\", \"profile\": \"VP_HighADV_env\", \"priority\": 999, \"depth_of_field\": true"
            + ", \"focus_mode\": \"FixedDistance\", \"distance\": 2, \"camera_settings\": \"Real\", \"focal_length_real\": 60, \"f_stop\": 20, \"image_sensor_height\": 4"
            + ", \"foreground_blur\": true, \"foreground_distance\": 0, \"bokeh\": true, \"bokeh_threshold\": 0.3, \"bokeh_intensity\": 0.3, \"max_brightness\": 3, \"max_blur_radius\": 2, \"max_distance\": 0.99"
            + ", \"applied\": false}}";
        private static int mapId = -1, mapZone = -1, mapCull, makerMask;
        private static bool mapDof;
        private static string mapZoneAsked = "";
        private static Light makerLight;
        private static bool makerLightWas;
        private static Func<bool> pendingReady;
        private static Action pendingThen;
        private static float pendingSince;
        private static string pendingWhat;

        private static bool OnMap { get { return mapId >= 0 && Env.Entity != null; } }

        private static void Pending(string what, Func<bool> ready, Action then)
        {
            pendingWhat = what; pendingReady = ready; pendingThen = then; pendingSince = Time.realtimeSinceStartup;
        }

        // A map by id or by its English or Japanese name; -1 when unknown.
        private static int FindMap(string text)
        {
            var contents = Env._contents;
            if (contents == null) return -1;
            int id;
            if (int.TryParse(text, NumberStyles.Integer, CultureInfo.InvariantCulture, out id)) return contents.ContainsKey(id) ? id : -1;
            string want = text.Replace(" ", "");
            for (id = 0; id < 1000; id++)
            {
                if (!contents.ContainsKey(id)) continue;
                Env.Content c = contents.GetValueOrDefault(id);
                if (c == null) continue;
                if (string.Equals((c.NameUS ?? "").Replace(" ", ""), want, StringComparison.OrdinalIgnoreCase) || (c.Name ?? "") == text) return id;
            }
            return -1;
        }

        // A time zone of AC.User.TimeZones by number or name.
        private static int ZoneOf(Case c)
        {
            if (string.IsNullOrEmpty(c.Zone)) return DefaultZone;
            int n;
            if (int.TryParse(c.Zone, NumberStyles.Integer, CultureInfo.InvariantCulture, out n)) return n;
            global::AC.User.TimeZones zone;
            if (Enum.TryParse(c.Zone, true, out zone)) return (int)zone;
            errors.Add(c.Name + ": unknown time zone " + c.Zone);
            return DefaultZone;
        }

        // Puts the maker on the line's map, or back in its own scene.
        private static void SetMap(Case c, HumanCustom maker)
        {
            if (c.Map == null)
            {
                if (mapId >= 0) LeaveMap(maker);
                return;
            }
            int id = FindMap(c.Map);
            if (id < 0) { errors.Add(c.Name + ": unknown map " + c.Map); return; }
            int zone = ZoneOf(c);
            bool dof = c.OneCam ? c.Dof && !c.NoDof : !c.NoDof;
            mapOneCam = c.OneCam;
            mapZoneAsked = c.Zone ?? "";
            mapCull = c.Cull;
            if (id == mapId)
            {
                // Manager.Environment.ChangeTimeZone: lights, ambient, fog
                // colour, sky and reflection probes of the other time zone.
                if (zone != mapZone) { Env.ChangeTimeZone(zone); mapZone = zone; }
                if (OnMap)
                {
                    LightCharacter(maker.MainCamera);
                    if (mapOneCam) DropRig(); else BuildRig(maker);
                    ApplyDof(dof, maker);
                }
                return;
            }
            if (mapId >= 0)
            {
                LeaveMap(maker);
                if (pendingReady != null) pendingThen = () => { RestoreFog(); LoadMap(id, zone, dof, maker); };
                else LoadMap(id, zone, dof, maker);
            }
            else LoadMap(id, zone, dof, maker);
        }

        private static void LoadMap(int id, int zone, bool dof, HumanCustom maker)
        {
            var g = Manager.Config.GraphicData;
            if (g != null && savedEffects != null) g.DepthOfField = dof;
            if (!fogSaved)
            {
                fogSaved = true;
                makerFog = RenderSettings.fog; makerFogMode = RenderSettings.fogMode;
                makerFogColor = RenderSettings.fogColor; makerFogDensity = RenderSettings.fogDensity;
            }
            // The loader the game's scenes use: loads the map scene on top
            // of the current one, with its lights, sky, volume, reflection
            // probes and the camera light prefab of the map.
            Env.Load(id, FadeCanvas.Fade.None, true, zone, false);
            mapId = id; mapZone = zone;
            Pending("loading map " + id, () => Env.Entity != null && !Env.IsLoading && Env.CurrentID == id, () => EnterMap(dof, maker));
        }

        private static void EnterMap(bool dof, HumanCustom maker)
        {
            Camera cam = maker.MainCamera;
            LightCharacter(cam);
            if (makerLight == null)
            {
                foreach (Light l in cam.GetComponentsInChildren<Light>(true))
                    if (l.transform.parent == cam.transform) { makerLight = l; break; }
                if (makerLight != null) { makerLightWas = makerLight.enabled; makerLight.enabled = false; }
                else errors.Add("the maker's light was not found; it may still be on");
                makerMask = cam.cullingMask;
                cam.cullingMask = ExploreCameraMask;
            }
            if (mapOneCam) DropRig(); else BuildRig(maker);
            ApplyDof(dof, maker);
            AicomiCapture.Logger.LogMessage("on map " + mapId + ", time zone " + mapZone);
        }

        // The two calls the game makes when a conversation opens on a map
        // (CommunicationUI.ChangeCameraStacking and Open). The first turns
        // the map's character light (AC.TimeZoneOfLight) on, makes it follow
        // the camera and sets it as the scene's sun; the second takes the
        // characters' layer out of the map's own key light (mode 0, the
        // first of AC.EnvironmentLight._overrideLayers). Repeated after a
        // time zone change, which brings another light of each kind.
        private static void LightCharacter(Camera cam)
        {
            Env.RefreshCameraLight(true, cam.transform, true);
            Env.Entity.ChangeCullingMode(mapCull);
        }


        // ---- The conversation's camera stack ----
        // In a conversation the game draws through Manager.CameraStack's
        // base camera with three overlays, added by
        // CommunicationUI.ChangeCameraStacking: _envCamera (index 0),
        // _uiCamera (1), _charaCamera (2); CameraStack.LateUpdate copies
        // the first one's position and rotation to the base camera. The
        // two cameras and their volumes are rebuilt here with the values
        // of the Explore scene (level8, Communication/root/
        // camera_communication): Camera and UniversalAdditionalCameraData
        // of camera_env and camera_chara, both on layer 5 at the same
        // place, and the volumes "Global Volume Camera env" (layer 1) and
        // "Global Volume Camera" (layer 3), global, priority 999, weight 1.
        // The profiles VP_HighADV_env and VP_HighADV (sharedassets8.assets)
        // hold one Beautify component each; the tables below are its
        // overridden parameters, name=value as raw bits (b: bool, i: 32
        // bit float, int, enum or layer mask). The UI camera is left out.
        private static GameObject rigRoot;
        private static Camera rigEnv, rigChara, rigBase;
        private static Volume rigEnvVolume, rigCharaVolume;
        private static bool mapOneCam, rigLive;
        private static string rigNote = "";

        private const string HighAdv =
            "disabled=b0;compareMode=b0;flipY=b0;hideInSceneView=b0;turboMode=b0;directWrite=b0;"
            + "ignoreDepthTexture=b0;downsampling=b0;optimizeBuildBeautifyAuto=b0;stripBeautifyTonemapping=b0;"
            + "stripBeautifyTonemappingACESFitted=b0;stripBeautifyTonemappingAGX=b0;stripBeautifySharpen=b0;"
            + "stripBeautifyDithering=b0;stripBeautifyEdgeAA=b0;stripBeautifyLUT=b0;stripBeautifyLUT3D=b0;"
            + "stripBeautifyColorTweaks=b0;stripBeautifyBloom=b0;stripBeautifyLensDirt=b0;"
            + "stripBeautifyChromaticAberration=b0;stripBeautifyDoF=b0;stripBeautifyDoFTransparentSupport=b0;"
            + "stripBeautifyEyeAdaptation=b0;stripBeautifyPurkinje=b0;stripBeautifyVignetting=b0;"
            + "stripBeautifyOutline=b0;stripBeautifyNightVision=b0;stripBeautifyThermalVision=b1;"
            + "stripBeautifyFrame=b0;optimizeBuildUnityPPSAuto=b0;stripUnityFilmGrain=b0;stripUnityDithering=b0;"
            + "stripUnityTonemapping=b0;stripUnityBloom=b0;stripUnityChromaticAberration=b0;stripUnityDistortion=b0;"
            + "stripUnityDebugVariants=b0;antialiasDepthThreshold=i3727c5ac;bloomIntensity=i40400000;"
            + "bloomThreshold=i3fa00000;bloomMaxBrightness=i3fc00000;bloomDepthAtten=i3c23d70a;"
            + "bloomNearAtten=i40200000;bloomExclusionLayerMask=i400;bloomAntiflicker=b1;"
            + "anamorphicFlaresIntensity=i0;anamorphicFlaresMaxBrightness=i0;sunFlaresIntensity=i0;depthOfField=b0;"
            + "depthOfFieldFocusMode=i2;depthOfFieldDistance=i40a00000;depthOfFieldCameraSettings=i1;"
            + "depthOfFieldFocalLength=i3dae147b;depthOfFieldFocalLengthReal=i42700000;depthOfFieldFStop=i41a00000;"
            + "depthOfFieldImageSensorHeight=i40800000;depthOfFieldTransparentSupport=b1;"
            + "depthOfFieldTransparentLayerMask=i400;depthOfFieldAlphaTestSupport=b1;"
            + "depthOfFieldAlphaTestLayerMask=i400;depthOfFieldForegroundBlur=b1;depthOfFieldForegroundBlurHQ=b1;"
            + "depthOfFieldForegroundBlurHQSpread=i40a00000;depthOfFieldForegroundDistance=i42480000;"
            + "depthOfFieldBokeh=b1;depthOfFieldBokehComposition=i1;depthOfFieldBokehThreshold=i3e99999a;"
            + "depthOfFieldBokehIntensity=i3e99999a;depthOfFieldDownsampling=i1;depthOfFieldMaxBrightness=i40400000;"
            + "depthOfFieldMaxBlurRadius=i40000000;depthOfFieldResolutionInvariant=b1;"
            + "depthOfFieldMaxDistance=i3f7d70a4;eyeAdaptationMinExposure=i3efae148;"
            + "eyeAdaptationMaxExposure=i424c6666;eyeAdaptationSpeedToLight=i3f800000;"
            + "eyeAdaptationSpeedToDark=i3f800000;eyeAdaptationMeteringMode=i0;"
            + "eyeAdaptationMinCameraDistance=i40e00000;outline=b0;blurIntensity=i0;";
        private const string HighAdvEnv =
            "disabled=b0;compareMode=b0;flipY=b0;hideInSceneView=b0;turboMode=b0;directWrite=b0;"
            + "ignoreDepthTexture=b0;downsampling=b0;optimizeBuildBeautifyAuto=b0;stripBeautifyTonemapping=b0;"
            + "stripBeautifyTonemappingACESFitted=b0;stripBeautifyTonemappingAGX=b0;stripBeautifySharpen=b0;"
            + "stripBeautifyDithering=b0;stripBeautifyEdgeAA=b0;stripBeautifyLUT=b0;stripBeautifyLUT3D=b0;"
            + "stripBeautifyColorTweaks=b0;stripBeautifyBloom=b0;stripBeautifyLensDirt=b0;"
            + "stripBeautifyChromaticAberration=b0;stripBeautifyDoF=b0;stripBeautifyDoFTransparentSupport=b0;"
            + "stripBeautifyEyeAdaptation=b0;stripBeautifyPurkinje=b0;stripBeautifyVignetting=b0;"
            + "stripBeautifyOutline=b0;stripBeautifyNightVision=b0;stripBeautifyThermalVision=b1;"
            + "stripBeautifyFrame=b0;optimizeBuildUnityPPSAuto=b0;stripUnityFilmGrain=b0;stripUnityDithering=b0;"
            + "stripUnityTonemapping=b0;stripUnityBloom=b0;stripUnityChromaticAberration=b0;stripUnityDistortion=b0;"
            + "stripUnityDebugVariants=b0;antialiasDepthThreshold=i3727c5ac;bloomIntensity=i40400000;"
            + "bloomThreshold=i3f99999a;bloomConservativeThreshold=b1;bloomMaxBrightness=i3fa66666;"
            + "bloomDepthAtten=i41200000;bloomNearAtten=i3f800000;bloomExclusionLayerMask=i400;bloomAntiflicker=b1;"
            + "anamorphicFlaresIntensity=i0;anamorphicFlaresMaxBrightness=i0;sunFlaresIntensity=i0;depthOfField=b1;"
            + "depthOfFieldFocusMode=i0;depthOfFieldDistance=i40000000;depthOfFieldCameraSettings=i1;"
            + "depthOfFieldFocalLength=i3dae147b;depthOfFieldFocalLengthReal=i42700000;depthOfFieldFStop=i41a00000;"
            + "depthOfFieldImageSensorHeight=i40800000;depthOfFieldTransparentSupport=b1;"
            + "depthOfFieldTransparentLayerMask=i400;depthOfFieldAlphaTestSupport=b1;"
            + "depthOfFieldAlphaTestLayerMask=i400;depthOfFieldForegroundBlur=b1;depthOfFieldForegroundBlurHQ=b1;"
            + "depthOfFieldForegroundBlurHQSpread=i40a00000;depthOfFieldForegroundDistance=i0;depthOfFieldBokeh=b1;"
            + "depthOfFieldBokehComposition=i1;depthOfFieldBokehThreshold=i3e99999a;"
            + "depthOfFieldBokehIntensity=i3e99999a;depthOfFieldDownsampling=i1;depthOfFieldMaxBrightness=i40400000;"
            + "depthOfFieldMaxBlurRadius=i40000000;depthOfFieldResolutionInvariant=b1;"
            + "depthOfFieldMaxDistance=i3f7d70a4;eyeAdaptationMinExposure=i3efae148;"
            + "eyeAdaptationMaxExposure=i424c6666;eyeAdaptationSpeedToLight=i3f800000;"
            + "eyeAdaptationSpeedToDark=i3f800000;eyeAdaptationMeteringMode=i0;"
            + "eyeAdaptationMinCameraDistance=i40e00000;outline=b0;blurIntensity=i0;";

        private static void BuildRig(HumanCustom maker)
        {
            if (rigRoot != null) return;
            rigRoot = new GameObject("renkatsu camera_communication");
            SceneManager.MoveGameObjectToScene(rigRoot, maker.gameObject.scene);
            rigEnv = RigCamera("camera_env", 6160, 10000f, 1 << 1);
            rigChara = RigCamera("camera_chara", 1024, 1000f, 1 << 3);
            rigEnvVolume = RigVolume("Global Volume Camera env", 1, "VP_HighADV_env", HighAdvEnv, rigEnv.transform);
            rigCharaVolume = RigVolume("Global Volume Camera", 3, "VP_HighADV", HighAdv, rigChara.transform);
            // AC.InstantVolume.Add, the component both volumes carry: the
            // map then switches their bloom, depth of field and vignette
            // with the graphics settings, as it does for its own profile.
            Env.Entity.AddVolume(rigEnvVolume, rigEnvVolume.sharedProfile);
            Env.Entity.AddVolume(rigCharaVolume, rigCharaVolume.sharedProfile);
            rigRoot.SetActive(false);
        }

        private static void DropRig()
        {
            if (rigRoot == null) return;
            try
            {
                if (Env.Entity != null)
                {
                    Env.Entity.RemoveVolume(rigEnvVolume, rigEnvVolume.sharedProfile);
                    Env.Entity.RemoveVolume(rigCharaVolume, rigCharaVolume.sharedProfile);
                }
            }
            catch (Exception ex) { errors.Add("camera stack: volumes not removed: " + ex.Message); }
            Destroy(rigEnvVolume.sharedProfile); Destroy(rigCharaVolume.sharedProfile);
            Destroy(rigRoot);
            rigRoot = null; rigEnv = null; rigChara = null; rigEnvVolume = null; rigCharaVolume = null;
        }

        private static Camera RigCamera(string name, int mask, float far, int volumeMask)
        {
            GameObject go = new GameObject(name);
            go.layer = 5;
            go.transform.SetParent(rigRoot.transform, false);
            Camera cam = go.AddComponent<Camera>();
            cam.clearFlags = CameraClearFlags.Skybox;
            cam.backgroundColor = new Color(0.19215687f, 0.3019608f, 0.4745098f, 0f);
            cam.nearClipPlane = 0.3f; cam.farClipPlane = far; cam.fieldOfView = 23f;
            cam.cullingMask = mask; cam.depth = 0f;
            cam.allowHDR = true; cam.allowMSAA = true; cam.useOcclusionCulling = true;
            UniversalAdditionalCameraData d = cam.GetUniversalAdditionalCameraData();
            d.renderType = CameraRenderType.Overlay;
            d.renderShadows = true;
            d.requiresDepthOption = CameraOverrideOption.UsePipelineSettings;
            d.requiresColorOption = CameraOverrideOption.UsePipelineSettings;
            d.SetRenderer(0);
            d.volumeLayerMask = volumeMask;
            d.volumeTrigger = null;
            d.renderPostProcessing = true;
            d.antialiasing = AntialiasingMode.None;
            d.antialiasingQuality = AntialiasingQuality.High;
            d.stopNaN = false; d.dithering = false; d.allowXRRendering = true;
            return cam;
        }

        private static Volume RigVolume(string name, int layer, string profileName, string table, Transform parent)
        {
            GameObject go = new GameObject(name);
            go.layer = layer;
            go.transform.SetParent(parent, false);
            Volume v = go.AddComponent<Volume>();
            v.isGlobal = true; v.priority = 999f; v.weight = 1f; v.blendDistance = 0f;
            VolumeProfile p = ScriptableObject.CreateInstance(Il2CppInterop.Runtime.Il2CppType.Of<VolumeProfile>()).Cast<VolumeProfile>();
            p.name = profileName;
            VolumeComponent comp = p.Add(Il2CppInterop.Runtime.Il2CppType.Of<global::Beautify.Universal.Beautify>(), false);
            comp.active = true;
            Il2CppType type = comp.GetIl2CppType();
            int set = 0;
            foreach (string entry in table.Split(';'))
            {
                if (entry.Length == 0) continue;
                int eq = entry.IndexOf('=');
                string field = entry.Substring(0, eq);
                Il2CppSystem.Reflection.FieldInfo info = type.GetField(field, Il2CppFlags.Public | Il2CppFlags.Instance);
                Il2CppSystem.Object boxed = info != null ? info.GetValue(comp) : null;
                VolumeParameter prm = boxed != null ? boxed.TryCast<VolumeParameter>() : null;
                IntPtr value = prm != null ? Il2CppInterop.Runtime.IL2CPP.GetIl2CppField(Il2CppInterop.Runtime.IL2CPP.il2cpp_object_get_class(prm.Pointer), "m_Value") : IntPtr.Zero;
                if (value == IntPtr.Zero) { errors.Add(profileName + ": no parameter " + field); continue; }
                int offset = (int)Il2CppInterop.Runtime.IL2CPP.il2cpp_field_get_offset(value);
                uint bits = Convert.ToUInt32(entry.Substring(eq + 2), 16);
                if (entry[eq + 1] == 'b') Marshal.WriteByte(prm.Pointer, offset, (byte)bits);
                else Marshal.WriteInt32(prm.Pointer, offset, unchecked((int)bits));
                prm.overrideState = true;
                set++;
            }
            v.sharedProfile = p;
            AicomiCapture.Logger.LogMessage(profileName + ": " + set + " overrides");
            return v;
        }

        // What the cameras stacked and switched before a stacked picture,
        // to put back after it.
        private static readonly List<Camera> rigStackOff = new List<Camera>();
        private static readonly List<Volume> rigVolumesOff = new List<Volume>();
        private static Vector3 rigBasePos;
        private static Quaternion rigBaseRot;
        private static float rigScaleWas;
        private static bool rigSwitcherWas, rigSwitcherObjectWas, rigAdded;

        private static bool RigOn()
        {
            rigNote = "";
            global::Manager.CameraStack stack = SingletonInitializer<global::Manager.CameraStack>._instance;
            rigBase = stack != null ? stack.BaseCamera : null;
            if (rigBase == null) { errors.Add("camera stack: no base camera, one camera used"); return false; }
            UniversalAdditionalCameraData baseData = rigBase.GetUniversalAdditionalCameraData();
            rigStackOff.Clear();
            if (baseData.cameraStack != null)
                foreach (Camera stacked in baseData.cameraStack)
                    if (stacked != null && stacked.enabled) { stacked.enabled = false; rigStackOff.Add(stacked); rigNote += "stacked before: " + stacked.name + "; "; }
            rigBasePos = rigBase.transform.position; rigBaseRot = rigBase.transform.rotation;
            // The maker's own volume is not there in play.
            rigVolumesOff.Clear();
            foreach (Volume v in FindObjectsOfType<Volume>())
                if (v.enabled && v.gameObject.scene.handle == rigRoot.scene.handle) { v.enabled = false; rigVolumesOff.Add(v); rigNote += "volume off: " + v.name + "; "; }
            rigRoot.SetActive(true);
            bool env = stack.Add(rigEnv, 0), chara = stack.Add(rigChara, 2);
            rigAdded = true;
            if (!env || !chara) rigNote += "CameraStack.Add returned " + env + ", " + chara + "; ";
            // CommunicationUI.Open: SetActiveAntialiasingSwitcher(true),
            // which sets the pipeline's render scale for the graphics
            // setting's anti-aliasing mode.
            rigScaleWas = UniversalRenderPipeline.asset.renderScale;
            try
            {
                var switcher = stack._antiAliasingSwitcher;
                if (switcher != null)
                {
                    rigSwitcherWas = switcher.enabled; rigSwitcherObjectWas = switcher.gameObject.activeSelf;
                    stack.SetActiveAntialiasingSwitcher(true);
                }
                else rigNote += "no anti-aliasing switcher; ";
            }
            catch (Exception ex) { rigNote += "anti-aliasing switcher: " + ex.Message + "; "; }
            rigLive = true;
            return true;
        }

        private static void RigOff()
        {
            if (!rigAdded) return;
            rigAdded = false; rigLive = false;
            global::Manager.CameraStack stack = SingletonInitializer<global::Manager.CameraStack>._instance;
            try
            {
                stack.Remove(rigEnv); stack.Remove(rigChara);
                var switcher = stack._antiAliasingSwitcher;
                if (switcher != null)
                {
                    if (switcher.gameObject.activeSelf != rigSwitcherObjectWas) switcher.gameObject.SetActive(rigSwitcherObjectWas);
                    if (switcher.enabled != rigSwitcherWas) switcher.enabled = rigSwitcherWas;
                }
            }
            catch (Exception ex) { errors.Add("camera stack: not fully restored: " + ex.Message); }
            UniversalRenderPipeline.asset.renderScale = rigScaleWas;
            foreach (Camera stacked in rigStackOff) stacked.enabled = true;
            rigStackOff.Clear();
            foreach (Volume v in rigVolumesOff) if (v != null) v.enabled = true;
            rigVolumesOff.Clear();
            if (rigBase != null) rigBase.transform.SetPositionAndRotation(rigBasePos, rigBaseRot);
            if (rigRoot != null) rigRoot.SetActive(false);
        }

        private static string CameraJson(Camera cam)
        {
            UniversalAdditionalCameraData d = cam.GetUniversalAdditionalCameraData();
            StringBuilder s = new StringBuilder("{\"name\": ").Append(Str(cam.name)).Append(", \"layer\": ").Append(cam.gameObject.layer);
            s.Append(", \"active\": ").Append(B(cam.gameObject.activeInHierarchy)).Append(", \"enabled\": ").Append(B(cam.enabled));
            s.Append(", \"clear\": ").Append(Str(cam.clearFlags.ToString())).Append(", \"culling_mask\": ").Append(cam.cullingMask);
            s.Append(", \"fov\": ").Append(F(cam.fieldOfView)).Append(", \"near\": ").Append(F(cam.nearClipPlane)).Append(", \"far\": ").Append(F(cam.farClipPlane));
            s.Append(", \"depth\": ").Append(F(cam.depth)).Append(", \"hdr\": ").Append(B(cam.allowHDR)).Append(", \"msaa\": ").Append(B(cam.allowMSAA));
            s.Append(", \"position\": ").Append(V(cam.transform.position)).Append(", \"rotation\": ").Append(Q(cam.transform.rotation));
            s.Append(", \"render_type\": ").Append(Str(d.renderType.ToString())).Append(", \"post_processing\": ").Append(B(d.renderPostProcessing));
            s.Append(", \"antialiasing\": ").Append(Str(d.antialiasing.ToString())).Append(", \"antialiasing_quality\": ").Append(Str(d.antialiasingQuality.ToString()));
            s.Append(", \"stop_nan\": ").Append(B(d.stopNaN)).Append(", \"dithering\": ").Append(B(d.dithering)).Append(", \"clear_depth\": ").Append(B(d.clearDepth));
            s.Append(", \"shadows\": ").Append(B(d.renderShadows)).Append(", \"depth_texture\": ").Append(Str(d.requiresDepthOption.ToString()));
            s.Append(", \"opaque_texture\": ").Append(Str(d.requiresColorOption.ToString())).Append(", \"volume_mask\": ").Append(d.volumeLayerMask.value);
            s.Append(", \"volume_trigger\": ").Append(Str(d.volumeTrigger != null ? d.volumeTrigger.name : ""));
            s.Append(", \"renderer\": ").Append(Str(d.scriptableRenderer != null ? d.scriptableRenderer.GetIl2CppType().Name : "")).Append(", \"features\": [");
            bool first = true;
            if (d.scriptableRenderer != null)
                foreach (ScriptableRendererFeature f in d.scriptableRenderer.rendererFeatures)
                {
                    if (f == null) continue;
                    s.Append(first ? "" : ", ").Append(Str(f.name + (f.isActive ? "" : " (off)")));
                    first = false;
                }
            s.Append("], \"stack\": [");
            first = true;
            if (d.renderType == CameraRenderType.Base && d.cameraStack != null)
                foreach (Camera stacked in d.cameraStack)
                {
                    if (stacked == null) continue;
                    s.Append(first ? "" : ", ").Append(Str(stacked.name + (stacked.isActiveAndEnabled ? "" : " (off)")));
                    first = false;
                }
            return s.Append("]").ToString();
        }

        // The blend of volumes a camera gets (URP updates it per camera of
        // a stack, from that camera's volume layer mask and trigger).
        private static string StackJson(Camera cam, UniversalAdditionalCameraData data)
        {
            StringBuilder s = new StringBuilder("[");
            VolumeManager.instance.Update(data.volumeTrigger != null ? data.volumeTrigger : cam.transform, data.volumeLayerMask);
            var stack = VolumeManager.instance.stack.components.GetEnumerator();
            bool first = true;
            while (stack.MoveNext())
            {
                s.Append(first ? "\n" : ",\n").Append(Component(stack.Current.Value, false));
                first = false;
            }
            return s.Append("]").ToString();
        }

        // The settings of the Beautify renderer feature: which cameras it
        // runs for is decided there.
        private static string FeatureJson(Camera cam)
        {
            StringBuilder s = new StringBuilder("{");
            UniversalAdditionalCameraData d = cam.GetUniversalAdditionalCameraData();
            bool first = true;
            if (d.scriptableRenderer != null)
                foreach (ScriptableRendererFeature f in d.scriptableRenderer.rendererFeatures)
                {
                    if (f == null || !f.GetIl2CppType().Name.Contains("Beautify")) continue;
                    Il2CppType type = f.GetIl2CppType();
                    s.Append("\"type\": ").Append(Str(type.FullName));
                    foreach (Il2CppSystem.Reflection.FieldInfo field in type.GetFields(Il2CppFlags.Public | Il2CppFlags.NonPublic | Il2CppFlags.Instance))
                    {
                        Il2CppType ft = field.FieldType;
                        if (!ft.IsPrimitive && !ft.IsEnum && ft.FullName != "UnityEngine.LayerMask" && ft.FullName != "UnityEngine.Rendering.Universal.RenderPassEvent") continue;
                        Il2CppSystem.Object boxed = field.GetValue(f);
                        string text = boxed != null ? boxed.ToString() : "";
                        if (ft.FullName == "UnityEngine.LayerMask" && boxed != null) text = boxed.Unbox<LayerMask>().value.ToString(CultureInfo.InvariantCulture);
                        s.Append(", ").Append(Str(field.Name)).Append(": ").Append(Str(text));
                    }
                    first = false;
                    break;
                }
            if (first) s.Append("\"type\": \"\"");
            return s.Append("}").ToString();
        }

        private static string RigJson(int warm)
        {
            StringBuilder s = new StringBuilder("\"camera_stack\": {\"mode\": ").Append(Str(rigLive ? "stack" : "one_camera"));
            if (!rigLive) return s.Append(", \"note\": \"the maker's camera with the Explore walking camera's mask and the map's volume\"}").ToString();
            s.Append(", \"source\": \"CommunicationUI.ChangeCameraStacking, Manager.CameraStack; level8 camera_communication; sharedassets8 VP_HighADV, VP_HighADV_env\"");
            s.Append(", \"left_out\": \"index 1, the conversation's UI camera\", \"note\": ").Append(Str(rigNote));
            s.Append(", \"render_scale\": ").Append(F(UniversalRenderPipeline.asset.renderScale)).Append(", \"render_scale_before\": ").Append(F(rigScaleWas));
            s.Append(", \"warm_draws\": ").Append(warm);
            s.Append(",\n\"base\": ").Append(CameraJson(rigBase)).Append("}");
            s.Append(",\n\"map_camera\": ").Append(CameraJson(rigEnv)).Append(", \"volume\": {\"name\": ").Append(Str(rigEnvVolume.name)).Append(", \"layer\": ").Append(rigEnvVolume.gameObject.layer);
            s.Append(", \"priority\": ").Append(F(rigEnvVolume.priority)).Append(", \"profile\": ").Append(Str(rigEnvVolume.sharedProfile.name)).Append("}");
            s.Append(", \"volume_stack\": ").Append(StackJson(rigEnv, rigEnv.GetUniversalAdditionalCameraData())).Append("}");
            s.Append(",\n\"character_camera\": ").Append(CameraJson(rigChara)).Append(", \"volume\": {\"name\": ").Append(Str(rigCharaVolume.name)).Append(", \"layer\": ").Append(rigCharaVolume.gameObject.layer);
            s.Append(", \"priority\": ").Append(F(rigCharaVolume.priority)).Append(", \"profile\": ").Append(Str(rigCharaVolume.sharedProfile.name)).Append("}");
            s.Append(", \"volume_stack\": \"the top-level volume_stack\"}");
            s.Append(",\n\"beautify_feature\": ").Append(FeatureJson(rigChara)).Append("}");
            return s.ToString();
        }

        private static void LeaveMap(HumanCustom maker)
        {
            DropRig();
            Scene own = maker.gameObject.scene;
            Scene map = Env.Entity != null ? Env.Entity.gameObject.scene : own;
            if (own.IsValid()) SceneManager.SetActiveScene(own);
            bool unloading = map.IsValid() && map.handle != own.handle;
            if (unloading) SceneManager.UnloadSceneAsync(map);
            Env._currentID = -1;
            mapId = -1; mapZone = -1;
            if (makerLight != null)
            {
                makerLight.enabled = makerLightWas;
                makerLight = null;
                maker.MainCamera.cullingMask = makerMask;
            }
            ApplyDof(false, maker);
            AicomiCapture.Logger.LogMessage("left the map");
            if (unloading) Pending("unloading the map", () => !map.IsValid() || !map.isLoaded, RestoreFog);
            else RestoreFog();
        }

        // While the map unloads, its component still switches the fog of
        // the active scene, by then the maker's again (seen: the maker's
        // fog came back on). Put back once the map is gone.
        private static bool fogSaved, makerFog;
        private static FogMode makerFogMode;
        private static Color makerFogColor;
        private static float makerFogDensity;

        private static void RestoreFog()
        {
            if (!fogSaved) return;
            fogSaved = false;
            RenderSettings.fog = makerFog; RenderSettings.fogMode = makerFogMode;
            RenderSettings.fogColor = makerFogColor; RenderSettings.fogDensity = makerFogDensity;
        }

        // Depth of field through the game's own switches: on a map
        // AC.EnvironmentComponent.BeautifySettingCache.Set(bloom, dof,
        // vignette), which the game calls with its graphics settings; in
        // the maker CameraEffect.Update. On means "as the profile has it".
        private static void ApplyDof(bool on, HumanCustom maker)
        {
            var g = Manager.Config.GraphicData;
            if (g == null) return;
            if (savedEffects != null) g.DepthOfField = on;
            else on = on && g.DepthOfField;
            if (OnMap)
            {
                mapDof = on;
                var caches = Env.Entity._beautify;
                if (caches == null || caches.Count == 0) { errors.Add("map " + mapId + ": no Beautify settings to switch depth of field on"); return; }
                for (int i = 0; i < caches.Count; i++) caches[i].Set(g.Bloom, on, g.Vignette);
            }
            else if (savedEffects != null && maker._cameraEffect != null) maker._cameraEffect.Update(g);
        }

        private static string Bundle(AssetBundleData d)
        {
            return d == null || string.IsNullOrEmpty(d.Bundle) ? "null" : "{\"bundle\": " + Str(d.Bundle) + ", \"asset\": " + Str(d.Asset) + "}";
        }

        // out/maps.json: Manager.Environment's tables as loaded.
        private static string MapList()
        {
            StringBuilder s = new StringBuilder("{\n\"time_zones\": [");
            bool first = true;
            foreach (global::AC.User.TimeZones z in Enum.GetValues(typeof(global::AC.User.TimeZones)))
            {
                s.Append(first ? "" : ", ").Append("{\"id\": ").Append((int)z).Append(", \"name\": ").Append(Str(z.ToString())).Append("}");
                first = false;
            }
            s.Append("],\n\"default_time_zone\": ").Append(DefaultZone).Append(",\n\"maps\": [");
            var contents = Env._contents;
            var lights = Env._cameraLightBundles;
            first = true;
            for (int id = 0; contents != null && id < 1000; id++)
            {
                if (!contents.ContainsKey(id)) continue;
                Env.Content c = contents.GetValueOrDefault(id);
                if (c == null) continue;
                s.Append(first ? "\n" : ",\n").Append("{\"id\": ").Append(id).Append(", \"name_us\": ").Append(Str(c.NameUS)).Append(", \"name\": ").Append(Str(c.Name));
                s.Append(", \"outdoor\": ").Append(B(c.IsOutdoor)).Append(", \"default_area\": ").Append(c.DefaultArea);
                s.Append(", \"scene\": ").Append(Bundle(c.MainAB)).Append(", \"sky\": ").Append(Bundle(c.SkyAB)).Append(", \"navmesh\": ").Append(Bundle(c.NavMeshAB));
                s.Append(", \"camera_light\": ").Append(lights != null && lights.ContainsKey(id) ? Bundle(lights.GetValueOrDefault(id)) : "null").Append("}");
                first = false;
            }
            if (contents == null) errors.Add("maps: the game's map table is not loaded");
            return s.Append("\n]\n}\n").ToString();
        }

        // out/methods.txt: "rva token Namespace.Class::Method/params" for
        // every method of the game's own assemblies, read from the running
        // game, so GameAssembly.dll can be read with a disassembler.
#pragma warning disable CA1416
        private static unsafe void WriteMethods(string file)
        {
            long gameBase = 0;
            foreach (System.Diagnostics.ProcessModule module in System.Diagnostics.Process.GetCurrentProcess().Modules)
                if (module.ModuleName == "GameAssembly.dll") { gameBase = (long)module.BaseAddress; break; }
            using (StreamWriter w = new StreamWriter(file, false, new UTF8Encoding(false)))
            {
                uint count = 0;
                IntPtr* assemblies = Il2CppInterop.Runtime.IL2CPP.il2cpp_domain_get_assemblies(Il2CppInterop.Runtime.IL2CPP.il2cpp_domain_get(), ref count);
                for (uint a = 0; a < count; a++)
                {
                    IntPtr image = Il2CppInterop.Runtime.IL2CPP.il2cpp_assembly_get_image(assemblies[a]);
                    string imageName = Marshal.PtrToStringAnsi(Il2CppInterop.Runtime.IL2CPP.il2cpp_image_get_name(image));
                    if (imageName != "Assembly-CSharp.dll" && imageName != "ILGLib.dll" && imageName != "UnityEngine.CoreModule.dll"
                        && imageName != "Unity.RenderPipelines.Universal.Runtime.dll" && imageName != "Unity.RenderPipelines.Core.Runtime.dll") continue;
                    uint classes = Il2CppInterop.Runtime.IL2CPP.il2cpp_image_get_class_count(image);
                    for (uint k = 0; k < classes; k++)
                    {
                        IntPtr klass = Il2CppInterop.Runtime.IL2CPP.il2cpp_image_get_class(image, k);
                        if (klass == IntPtr.Zero) continue;
                        string name = Marshal.PtrToStringAnsi(Il2CppInterop.Runtime.IL2CPP.il2cpp_class_get_name(klass));
                        IntPtr outer = klass;
                        for (IntPtr d = Il2CppInterop.Runtime.IL2CPP.il2cpp_class_get_declaring_type(klass); d != IntPtr.Zero; d = Il2CppInterop.Runtime.IL2CPP.il2cpp_class_get_declaring_type(d))
                        {
                            name = Marshal.PtrToStringAnsi(Il2CppInterop.Runtime.IL2CPP.il2cpp_class_get_name(d)) + "+" + name;
                            outer = d;
                        }
                        string space = Marshal.PtrToStringAnsi(Il2CppInterop.Runtime.IL2CPP.il2cpp_class_get_namespace(outer));
                        if (!string.IsNullOrEmpty(space)) name = space + "." + name;
                        IntPtr iter = IntPtr.Zero, method;
                        while ((method = Il2CppInterop.Runtime.IL2CPP.il2cpp_class_get_methods(klass, ref iter)) != IntPtr.Zero)
                        {
                            long code = (long)(*(IntPtr*)method);
                            if (code == 0) continue;
                            w.Write((code - gameBase).ToString("x", CultureInfo.InvariantCulture));
                            w.Write(' ');
                            w.Write(Il2CppInterop.Runtime.IL2CPP.il2cpp_method_get_token(method));
                            w.Write(' ');
                            w.Write(name + "::" + Marshal.PtrToStringAnsi(Il2CppInterop.Runtime.IL2CPP.il2cpp_method_get_name(method)) + "/" + Il2CppInterop.Runtime.IL2CPP.il2cpp_method_get_param_count(method));
                            w.Write('\n');
                        }
                    }
                    w.Flush();
                }
            }
        }
#pragma warning restore CA1416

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

        private static bool listed, moved;

        // freeze=K: stop the physics once the case has settled (MagicaCloth
        // time scale 0, DynamicBone off), then wait K frames before the shot.
        // Later cases with freeze shoot the same stopped state, for A/B
        // pictures; a case without freeze lets it move again.
        // freeze=K:time also stops game time; that turns the eyes and face
        // a little away from the live pose.
        // RENKATSU_FREEZE_OFF=1 (tests) also switches off the look, face, lip
        // sync and IK controllers; that changes the held pose.
        private static readonly string[] Physics = { "DynamicBone" };
        private static readonly string[] Moving = { "EyeLookController", "EyeLookCalc", "EyeLookMaterialControll", "NeckLookControllerVer2", "NeckLookCalcVer2", "FaceBlendShape", "uLipSync", "uLipSyncBlendShape", "DynamicBone", "FullBodyBipedIK" };
        private static readonly List<Behaviour> frozen = new List<Behaviour>();
        private static bool isFrozen;

        private static void Freeze(bool on, bool time = false)
        {
            if (on == isFrozen) return;
            isFrozen = on;
            if (on)
            {
                HumanCustom maker = SingletonInitializer<HumanCustom>._instance;
                Human human = maker != null ? maker.Human : null;
                // Switching the controllers off changes the held pose (they
                // build part of it every frame), so by default only time stops;
                // RENKATSU_FREEZE_OFF=1 also switches them off, for tests.
                string[] stop = Environment.GetEnvironmentVariable("RENKATSU_FREEZE_OFF") == "1" ? Moving : Physics;
                if (human != null)
                    foreach (Behaviour b in human.gameObject.GetComponentsInChildren<Behaviour>(false))
                        if (b.enabled && Array.IndexOf(stop, b.GetIl2CppType().Name) >= 0) { b.enabled = false; frozen.Add(b); }
            }
            else
            {
                foreach (Behaviour b in frozen) if (b != null) b.enabled = true;
                frozen.Clear();
            }
            try { MagicaCloth.CreateSingleton<MagicaCloth.MagicaPhysicsManager>.Instance.SetGlobalTimeScale(on ? 0f : 1f); }
            catch (Exception ex) { AicomiCapture.Logger.LogWarning("MagicaCloth time scale: " + ex.Message); }
            Time.timeScale = on && time ? 0f : 1f;
            AicomiCapture.Logger.LogMessage(on ? "freeze: physics stopped, " + frozen.Count + " components off" + (time ? ", game time stopped" : "") : "freeze: released");
        }

        private static List<UniversalAdditionalCameraData> rigPosts;
        private static List<bool> rigPostWas, rigDitherWas;
        private static int shootWarm;
        private const int StackWarm = 20;

        private static void Shoot(Case c)
        {
            HumanCustom maker = SingletonInitializer<HumanCustom>._instance;
            Camera cam = maker != null && maker.MainCamera != null ? maker.MainCamera : Camera.main;
            if (cam == null) { AicomiCapture.Logger.LogWarning("no main camera"); errors.Add(c.Name + ": no main camera"); return; }
            string dir = Path.Combine(Root, "out");
            Directory.CreateDirectory(dir);
            string outBase = Path.Combine(dir, c.Name);

            Transform t = cam.transform;
            Vector3 pos = t.position; Quaternion rot = t.rotation; float fov = cam.fieldOfView; int mask = cam.cullingMask;
            CameraClearFlags clear = cam.clearFlags; Color background = cam.backgroundColor;
            UniversalAdditionalCameraData data = cam.GetUniversalAdditionalCameraData();
            bool post = data.renderPostProcessing, dither = data.dithering;
            List<ScriptableRendererFeature> off = new List<ScriptableRendererFeature>();
            // Cameras stacked on the main one (the maker's backdrop and front
            // layers) would draw into the picture too: off while capturing.
            List<Camera> stackOff = new List<Camera>();
            int msaa = c.Msaa > 0 ? c.Msaa : Mathf.Max(1, UniversalRenderPipeline.asset.msaaSampleCount);
            float aspect = (float)c.Width / c.Height;
            Human human = maker != null ? maker.Human : null;
            // Test switch: list the character's components once, to find
            // what keeps moving while the pose is held.
            if (human != null && !listed && Environment.GetEnvironmentVariable("RENKATSU_CAPTURE_LIST") == "1")
            {
                listed = true;
                var seen = new Dictionary<string, int>();
                foreach (Behaviour b in human.gameObject.GetComponentsInChildren<Behaviour>(true))
                {
                    string k = b.GetIl2CppType().FullName + (b.isActiveAndEnabled ? "" : " (off)");
                    seen[k] = seen.TryGetValue(k, out int n) ? n + 1 : 1;
                }
                foreach (var kv in seen) AicomiCapture.Logger.LogMessage("component: " + kv.Key + " x" + kv.Value);
            }
            bool onMap = OnMap;
            if (onMap) LightCharacter(cam);
            Light key = KeyLight();
            // Local: on a map the light hangs under an object that follows the
            // camera, so a world rotation put back while that object is still
            // at a view's place would turn the light for every later line.
            Quaternion keyRot = key != null ? key.transform.localRotation : Quaternion.identity;
            float keyPower = key != null ? key.intensity : 0f;
            Place(c, human, cam, aspect);
            // On a map the picture goes through the conversation's camera
            // stack unless the line says onecam.
            bool stacked = false;
            var posts = new List<UniversalAdditionalCameraData>();
            try
            {
                stacked = onMap && !mapOneCam && rigRoot != null && RigOn();
                // Beautify eases its focus distance towards the profile's on
                // every draw (BeautifyRenderPass.UpdateDepthOfFieldData: lerp
                // by focus speed x Time.unscaledDeltaTime x 30, at most 1), so
                // a first draw is out of focus. Play reaches the profile's
                // distance within a few frames; 20 draws get as close as
                // the picture can show.
                int warm = c.Warm >= 0 ? c.Warm : stacked ? StackWarm : 0;
                shootWarm = warm;
                posts.Add(data);
                if (stacked)
                {
                    posts.Add(rigBase.GetUniversalAdditionalCameraData());
                    posts.Add(rigEnv.GetUniversalAdditionalCameraData());
                    posts.Add(rigChara.GetUniversalAdditionalCameraData());
                }
                var postWas = new List<bool>();
                var ditherWas = new List<bool>();
                foreach (UniversalAdditionalCameraData d in posts) { postWas.Add(d.renderPostProcessing); ditherWas.Add(d.dithering); }
                rigPosts = posts; rigPostWas = postWas; rigDitherWas = ditherWas;
                if (data.cameraStack != null)
                    foreach (Camera inStack in data.cameraStack)
                        if (inStack != null && inStack.enabled) { inStack.enabled = false; stackOff.Add(inStack); }
                if (!c.KeepUi) cam.cullingMask = mask & ~(1 << UiLayer);
                if (c.NoDither) foreach (UniversalAdditionalCameraData d in posts) d.dithering = false;
                if (c.HasBg && !onMap) { cam.clearFlags = CameraClearFlags.SolidColor; cam.backgroundColor = new Color(c.Bg.x, c.Bg.y, c.Bg.z, 1f); }
                if (key != null && c.LightPower >= 0f) key.intensity = c.LightPower;
                // Each view is placed and drawn inside this one call, so the
                // game's own camera scripts cannot move it in between.
                foreach (View v in c.Views)
                {
                    if (!v.Placed) continue;
                    t.position = v.Position; t.rotation = v.Rotation; cam.fieldOfView = v.Fov;
                    // On a map the character light follows the camera in its
                    // own Update (AC.TimeZoneOfLight); run it now that the
                    // camera stands where this picture is taken from.
                    if (onMap && Env.CameraLight != null) Env.CameraLight.Update();
                    // The maker's light hangs under the camera: set its world
                    // direction after the camera has moved.
                    if (c.HasLight && key != null) key.transform.rotation = Quaternion.LookRotation(c.LightDir);
                    if (key != null) { v.LightDir = key.transform.forward; v.HasLight = true; }
                    cam.aspect = aspect;
                    v.WorldToCamera = cam.worldToCameraMatrix; v.Projection = cam.projectionMatrix;
                    cam.ResetAspect();
                    Camera draw = cam;
                    if (stacked)
                    {
                        // Both cameras sit at one place in the scene; the
                        // base camera gets the same (CameraStack.LateUpdate).
                        rigRoot.transform.SetPositionAndRotation(v.Position, v.Rotation);
                        rigBase.transform.SetPositionAndRotation(v.Position, v.Rotation);
                        rigEnv.fieldOfView = v.Fov; rigChara.fieldOfView = v.Fov;
                        rigChara.aspect = aspect;
                        v.WorldToCamera = rigChara.worldToCameraMatrix; v.Projection = rigChara.projectionMatrix;
                        rigChara.ResetAspect();
                        draw = rigBase;
                    }

                    string shot = outBase + "." + v.Name;
                    for (int i = 0; i < warm; i++) Render(draw, c, msaa, null);
                    Render(draw, c, msaa, shot + ".game.png");
                    if (c.Hdr) RenderHdr(draw, c, msaa, shot + ".game.rgbah");
                    foreach (UniversalAdditionalCameraData d in posts) d.renderPostProcessing = false;
                    Render(draw, c, msaa, shot + ".nopost.png");
                    if (c.Hdr) RenderHdr(draw, c, msaa, shot + ".nopost.rgbah");
                    foreach (UniversalAdditionalCameraData d in posts)
                    {
                        if (d.scriptableRenderer == null) continue;
                        foreach (ScriptableRendererFeature f in d.scriptableRenderer.rendererFeatures)
                        {
                            if (f != null && f.isActive) { f.SetActive(false); off.Add(f); }
                        }
                    }
                    Render(draw, c, msaa, shot + ".plain.png");
                    foreach (ScriptableRendererFeature f in off) f.SetActive(true);
                    off.Clear();
                    if (stacked)
                    {
                        // The character camera's layer alone, without
                        // post-processing, over magenta: tells which pixels
                        // of the picture are the character.
                        CameraClearFlags baseClear = rigBase.clearFlags; Color baseColor = rigBase.backgroundColor;
                        rigEnv.enabled = false;
                        rigBase.clearFlags = CameraClearFlags.SolidColor; rigBase.backgroundColor = new Color(1f, 0f, 1f, 1f);
                        Render(draw, c, 1, shot + ".chara.png");
                        rigBase.clearFlags = baseClear; rigBase.backgroundColor = baseColor;
                        rigEnv.enabled = true;
                    }
                    for (int i = 0; i < posts.Count; i++) posts[i].renderPostProcessing = postWas[i];
                }
                // Written last, with post-processing and features back on, so
                // the shader globals are those of the last game picture's set-up.
                File.WriteAllText(outBase + ".json", Describe(cam, data, c, key, msaa), new UTF8Encoding(false));
                if (c.Dump)
                {
                    try { Dump(human, outBase + ".dump.json"); }
                    catch (Exception ex) { errors.Add(c.Name + ": dump failed: " + ex.Message); AicomiCapture.Logger.LogWarning("dump failed: " + ex); }
                }
                if (c.Shapes)
                {
                    try { ShapeDump(human, outBase + ".shapes.json"); }
                    catch (Exception ex) { errors.Add(c.Name + ": shapes failed: " + ex.Message); AicomiCapture.Logger.LogWarning("shapes failed: " + ex); }
                }
                AicomiCapture.Logger.LogMessage("captured " + c.Name);
            }
            finally
            {
                foreach (ScriptableRendererFeature f in off) f.SetActive(true);
                foreach (Camera stackedCamera in stackOff) stackedCamera.enabled = true;
                data.renderPostProcessing = post;
                data.dithering = dither;
                if (rigPosts != null)
                    for (int i = 0; i < rigPosts.Count && i < rigPostWas.Count; i++)
                    {
                        if (rigPosts[i] == null) continue;
                        rigPosts[i].renderPostProcessing = rigPostWas[i]; rigPosts[i].dithering = rigDitherWas[i];
                    }
                rigPosts = null;
                RigOff();
                cam.clearFlags = clear; cam.backgroundColor = background;
                cam.cullingMask = mask; cam.fieldOfView = fov; t.position = pos; t.rotation = rot;
                if (key != null) { key.transform.localRotation = keyRot; key.intensity = keyPower; }
                if (onMap && Env.CameraLight != null) Env.CameraLight.Update();
            }
        }

        // Where each view's camera goes, as the CharaStudio tool does it:
        // body, back and side frame the character's drawn surfaces, face its
        // head, zoom a bone, cam a given place. The character faces +z in
        // the maker.
        private static void Place(Case c, Human human, Camera cam, float aspect)
        {
            float fov = cam.fieldOfView;
            Renderer[] all = new Renderer[0], head = new Renderer[0];
            Transform bones = null;
            Vector3 forward = Vector3.forward;
            if (human != null)
            {
                GameObject top = human.objTop != null ? human.objTop : human.gameObject;
                all = top.GetComponentsInChildren<Renderer>(false);
                if (human.face != null && human.face.objHeadBone != null) head = human.face.objHeadBone.GetComponentsInChildren<Renderer>(false);
                bones = human.body != null && human.body._objBone != null ? human.body._objBone.transform : top.transform;
                forward = top.transform.forward;
            }
            foreach (View v in c.Views)
            {
                v.Fov = v.Fov > 0f ? v.Fov : c.Fov > 0f ? c.Fov : fov;
                if (v.Kind == "seen")
                {
                    v.Position = cam.transform.position; v.Rotation = cam.transform.rotation; v.Fov = fov;
                    v.Placed = true;
                    continue;
                }
                if (v.Kind == "cam")
                {
                    v.Position = v.From; v.Rotation = Quaternion.LookRotation(v.To - v.From, Vector3.up);
                    v.Distance = (v.To - v.From).magnitude;
                    v.Placed = true;
                    continue;
                }
                if (human == null) { errors.Add(c.Name + "." + v.Name + ": needs the maker's character"); continue; }
                if (v.Kind == "body") Frame(v, ExactBounds(all), 1.05f, aspect, forward, false);
                else if (v.Kind == "face")
                {
                    // Wide enough to keep most of the hair in the picture.
                    if (head.Length == 0) { errors.Add(c.Name + ".face: no head found"); continue; }
                    Frame(v, ExactBounds(head), 1.7f, aspect, forward, false);
                }
                else if (v.Kind == "back" || v.Kind == "side")
                {
                    Vector3 dir = Quaternion.AngleAxis(v.Kind == "back" ? 180f : 90f, Vector3.up) * forward;
                    Frame(v, ExactBounds(all), 1.05f, aspect, dir, true);
                }
                else
                {
                    Vector3 target = Vector3.zero;
                    string[] names = v.Bone.Split('+');
                    bool found = true;
                    foreach (string n in names)
                    {
                        Transform bone = FindBone(bones, n.Trim());
                        if (bone == null)
                        {
                            List<string> like = new List<string>();
                            Similar(bones, "head", like);
                            errors.Add(c.Name + "." + v.Name + ": no bone " + n + "; bones with head in the name: " + string.Join(" ", like));
                            found = false;
                            break;
                        }
                        v.Bone = v.Bone.Replace(n, bone.name);
                        target += bone.position / names.Length;
                    }
                    if (!found) continue;
                    Vector3 dir = Quaternion.AngleAxis(v.Yaw, Vector3.up) * forward;
                    dir = Quaternion.AngleAxis(-v.Pitch, Vector3.Cross(Vector3.up, dir)) * dir;
                    v.Distance = v.Half / Mathf.Tan(v.Fov * 0.5f * Mathf.Deg2Rad);
                    v.Position = target + dir * v.Distance;
                    v.Rotation = Quaternion.LookRotation(-dir, Vector3.up);
                    v.Placed = true;
                }
            }
        }

        // The camera at `dir` from the box, far enough that the box (with a
        // margin) fills the picture's height or width.
        private static void Frame(View v, Bounds box, float margin, float aspect, Vector3 dir, bool anySide)
        {
            float wide = anySide ? Mathf.Max(box.extents.x, box.extents.z) : box.extents.x;
            float half = Mathf.Max(box.extents.y, wide / aspect) * margin;
            float depth = anySide ? wide : box.extents.z;
            v.Distance = half / Mathf.Tan(v.Fov * 0.5f * Mathf.Deg2Rad) + depth;
            v.Half = half;
            v.Position = box.center + dir * v.Distance;
            v.Rotation = Quaternion.LookRotation(-dir, Vector3.up);
            v.Placed = true;
        }

        // Bounds of the drawn surfaces as posed. Renderer.bounds is far too
        // loose for skinned meshes, so those are baked and measured.
        private static Bounds ExactBounds(Renderer[] renderers)
        {
            Vector3 lo = new Vector3(float.MaxValue, float.MaxValue, float.MaxValue);
            Vector3 hi = new Vector3(float.MinValue, float.MinValue, float.MinValue);
            Mesh baked = new Mesh();
            foreach (Renderer r in renderers)
            {
                if (r == null || !r.enabled || !r.gameObject.activeInHierarchy) continue;
                SkinnedMeshRenderer skinned = r.TryCast<SkinnedMeshRenderer>();
                if (skinned != null && skinned.sharedMesh != null)
                {
                    skinned.BakeMesh(baked);
                    // Baked vertices already include the scale.
                    Matrix4x4 m = Matrix4x4.TRS(r.transform.position, r.transform.rotation, Vector3.one);
                    foreach (Vector3 p in baked.vertices)
                    {
                        Vector3 w = m.MultiplyPoint3x4(p);
                        lo = Vector3.Min(lo, w);
                        hi = Vector3.Max(hi, w);
                    }
                }
                else
                {
                    lo = Vector3.Min(lo, r.bounds.min);
                    hi = Vector3.Max(hi, r.bounds.max);
                }
            }
            Destroy(baked);
            Bounds box = new Bounds();
            if (lo.x <= hi.x) box.SetMinMax(lo, hi);
            return box;
        }

        private static void Similar(Transform root, string part, List<string> found)
        {
            if (found.Count >= 12) return;
            if (root.name.IndexOf(part, StringComparison.OrdinalIgnoreCase) >= 0) found.Add(root.name);
            for (int i = 0; i < root.childCount; i++) Similar(root.GetChild(i), part, found);
        }

        private static Transform FindBone(Transform root, string name)
        {
            if (string.Equals(root.name, name, StringComparison.OrdinalIgnoreCase)) return root;
            for (int i = 0; i < root.childCount; i++)
            {
                Transform found = FindBone(root.GetChild(i), name);
                if (found != null) return found;
            }
            return null;
        }

        // URP sizes the camera's working picture after its target. On screen
        // that is the URP asset's HDR format (B10G11R11 float), converted to
        // 8 bit only at the end; an 8 bit target would clamp the frame at 1
        // before Beautify. So the picture is drawn into the same float
        // format and converted to 8 bit sRGB afterwards.
        private static RenderTextureFormat DrawFormat
        {
            get
            {
                return SystemInfo.SupportsRenderTextureFormat(RenderTextureFormat.RGB111110Float)
                    ? RenderTextureFormat.RGB111110Float : RenderTextureFormat.ARGBHalf;
            }
        }

        private static void Render(Camera cam, Case c, int msaa, string path)
        {
            RenderTexture rt = RenderTexture.GetTemporary(c.Width, c.Height, 24, DrawFormat, RenderTextureReadWrite.Linear, msaa);
            RenderTexture ldr = RenderTexture.GetTemporary(c.Width, c.Height, 0, RenderTextureFormat.ARGB32, RenderTextureReadWrite.sRGB, 1);
            Texture2D tex = new Texture2D(c.Width, c.Height, TextureFormat.RGB24, false);
            RenderTexture oldTarget = cam.targetTexture, oldActive = RenderTexture.active;
            try
            {
                cam.targetTexture = rt;
                cam.Render();
                if (path == null) return;
                Graphics.Blit(rt, ldr);
                RenderTexture.active = ldr;
                tex.ReadPixels(new Rect(0, 0, c.Width, c.Height), 0, 0, false);
                File.WriteAllBytes(path, ImageConversion.EncodeToPNG(tex));
                // Test switch: draw the same frame again, to tell drawing
                // that changes over time from drawing that is not repeatable.
                if (Environment.GetEnvironmentVariable("RENKATSU_CAPTURE_TWICE") == "1")
                {
                    cam.Render();
                    Graphics.Blit(rt, ldr);
                    RenderTexture.active = ldr;
                    tex.ReadPixels(new Rect(0, 0, c.Width, c.Height), 0, 0, false);
                    File.WriteAllBytes(path.Substring(0, path.Length - 4) + ".twice.png", ImageConversion.EncodeToPNG(tex));
                }
            }
            finally
            {
                cam.targetTexture = oldTarget;
                cam.ResetAspect();
                RenderTexture.active = oldActive;
                RenderTexture.ReleaseTemporary(rt);
                RenderTexture.ReleaseTemporary(ldr);
                Destroy(tex);
            }
        }

        // The same picture into a linear half-float target, written raw
        // (width x height x 4 half floats, bottom row first).
        private static void RenderHdr(Camera cam, Case c, int msaa, string path)
        {
            RenderTexture rt = RenderTexture.GetTemporary(c.Width, c.Height, 24, RenderTextureFormat.ARGBHalf, RenderTextureReadWrite.Linear, msaa);
            Texture2D tex = new Texture2D(c.Width, c.Height, TextureFormat.RGBAHalf, false, true);
            RenderTexture oldTarget = cam.targetTexture, oldActive = RenderTexture.active;
            try
            {
                cam.targetTexture = rt;
                cam.Render();
                RenderTexture.active = rt;
                tex.ReadPixels(new Rect(0, 0, c.Width, c.Height), 0, 0, false);
                byte[] raw = tex.GetRawTextureData();
                File.WriteAllBytes(path, raw);
            }
            catch (Exception ex) { errors.Add(c.Name + ": hdr picture failed: " + ex.Message); }
            finally
            {
                cam.targetTexture = oldTarget;
                cam.ResetAspect();
                RenderTexture.active = oldActive;
                RenderTexture.ReleaseTemporary(rt);
                Destroy(tex);
            }
        }

        private static readonly string[] BeautifyNames =
        {
            "_Params", "_Sharpen", "_Bloom", "_FXColor", "_ColorBoost", "_TintColor", "_ColorTemp", "_AntialiasData",
            "_BloomWeights", "_BloomWeights2", "_BloomTint", "_BloomTint0", "_BloomTint1", "_BloomTint2", "_BloomTint3",
            "_BloomTint4", "_BloomTint5", "_BloomSpread", "_Dirt", "_BokehData", "_BokehData2", "_BokehData3", "_Vignetting",
            "_VignettingAspectRatio", "_VignettingCenter", "_CompareParams", "_Purkinje", "_EyeAdaptation", "_AFData", "_AFTint",
            "_Outline", "_BlurScale", "_FXData", "_SunData", "_FrameColor", "_FrameData", "_TonemapAGXGamma", "_BloomDepthThreshold",
            "_BloomNearThreshold", "_AFDepthThreshold", "_AFNearThreshold", "_FlipY", "_Color",
        };

        private static readonly string[] GlobalVectors =
        {
            "_MainLightPosition", "_MainLightColor", "_MainLightShadowParams", "_MainLightShadowmapSize", "_MainLightShadowOffset0",
            "_MainLightShadowOffset1", "_CascadeShadowSplitSpheres0", "_CascadeShadowSplitSpheres1", "_CascadeShadowSplitSpheres2",
            "_CascadeShadowSplitSpheres3", "_CascadeShadowSplitSphereRadii", "_AmbientOcclusionParam", "_GlossyEnvironmentColor",
            "_GlossyEnvironmentCubeMap_HDR", "unity_AmbientSky", "unity_AmbientEquator", "unity_AmbientGround", "_SubtractiveShadowColor",
            "_AdditionalLightsCount", "_ScaledScreenParams", "_ZBufferParams", "unity_FogParams", "unity_FogColor", "_SSAOParams",
            "_MainLightOcclusionProbes", "_AdditionalShadowParams",
        };

        private static readonly string[] GlobalKeywords =
        {
            "_MAIN_LIGHT_SHADOWS", "_MAIN_LIGHT_SHADOWS_CASCADE", "_MAIN_LIGHT_SHADOWS_SCREEN", "_SHADOWS_SOFT", "_SHADOWS_SOFT_LOW",
            "_SHADOWS_SOFT_MEDIUM", "_SHADOWS_SOFT_HIGH", "_ADDITIONAL_LIGHTS", "_ADDITIONAL_LIGHTS_VERTEX", "_ADDITIONAL_LIGHT_SHADOWS",
            "_LIGHT_LAYERS", "_FORWARD_PLUS", "_SCREEN_SPACE_OCCLUSION", "_REFLECTION_PROBE_BLENDING", "_REFLECTION_PROBE_BOX_PROJECTION",
            "_WRITE_RENDERING_LAYERS", "_DBUFFER_MRT1", "FOG_EXP2", "FOG_LINEAR", "_LIGHT_COOKIES", "LIGHTMAP_ON",
        };

        private static readonly string[] GlobalTextures =
        {
            "_Lamp", "_MainLightShadowmapTexture", "_AdditionalLightsShadowmapTexture", "_ScreenSpaceOcclusionTexture",
            "_CameraDepthTexture", "_CameraOpaqueTexture", "_CameraNormalsTexture", "_GlossyEnvironmentCubeMap", "unity_SpecCube0",
        };

        private static readonly string[] PassNames =
        {
            "ShadowCaster", "SRPDefaultUnlit", "UniversalForward", "UniversalForwardOnly", "DepthOnly", "DepthNormalsOnly", "DepthNormals",
        };

        // Everything a renderer needs to be drawn as the game does it:
        // materials per part, Beautify's uniforms, the pipeline asset.
        private struct Trs { public Vector3 P, R, S; }

        private static string V3s(Vector3 v) { return "[" + F(v.x) + ", " + F(v.y) + ", " + F(v.z) + "]"; }

        private static Trs[] ReadTrs(List<Transform> bones)
        {
            Trs[] a = new Trs[bones.Count];
            for (int i = 0; i < a.Length; i++) a[i] = new Trs { P = bones[i].localPosition, R = bones[i].localEulerAngles, S = bones[i].localScale };
            return a;
        }

        private static string AllTrs(List<Transform> bones)
        {
            StringBuilder s = new StringBuilder("[");
            for (int i = 0; i < bones.Count; i++)
            {
                Transform t = bones[i];
                s.Append(i == 0 ? "\n" : ",\n").Append("{\"n\": ").Append(Str(t.name)).Append(", \"p\": ").Append(Str(t.parent != null ? t.parent.name : ""))
                    .Append(", \"lp\": ").Append(V3s(t.localPosition)).Append(", \"le\": ").Append(V3s(t.localEulerAngles))
                    .Append(", \"lq\": ").Append(V4(new Vector4(t.localRotation.x, t.localRotation.y, t.localRotation.z, t.localRotation.w)))
                    .Append(", \"ls\": ").Append(V3s(t.localScale)).Append(", \"wp\": ").Append(V3s(t.position)).Append("}");
            }
            return s.Append("]").ToString();
        }

        // The bones that differ from `was`, and the slider sources.
        private static string Moved(List<Transform> bones, Trs[] was, ILLGAMES.Unity.ShapeInfoBase sib, int sources)
        {
            StringBuilder s = new StringBuilder("{\"bones\": {");
            bool first = true;
            for (int i = 0; i < bones.Count; i++)
            {
                Transform t = bones[i];
                Vector3 p = t.localPosition, r = t.localEulerAngles, sc = t.localScale;
                if ((p - was[i].P).sqrMagnitude < 1e-12f && (sc - was[i].S).sqrMagnitude < 1e-12f && Quaternion.Angle(Quaternion.Euler(r), Quaternion.Euler(was[i].R)) < 1e-3f) continue;
                s.Append(first ? "" : ", ").Append(Str(t.name)).Append(": [").Append(V3s(p)).Append(", ").Append(V3s(r)).Append(", ").Append(V3s(sc)).Append("]");
                first = false;
            }
            s.Append("}");
            if (sib != null && sources > 0)
            {
                try
                {
                    var d = sib._dictSrc.TryCast<Il2CppSystem.Collections.Generic.Dictionary<int, ILLGAMES.Unity.ShapeInfoBase.BoneInfo>>();
                    if (d != null)
                    {
                        s.Append(", \"src\": {"); first = true;
                        for (int i = 0; i < sources; i++)
                        {
                            if (!d.ContainsKey(i)) continue;
                            var b = d[i];
                            s.Append(first ? "" : ", ").Append("\"").Append(i).Append("\": [").Append(V3s(b.vctPos)).Append(", ").Append(V3s(b.vctRot)).Append(", ").Append(V3s(b.vctScl)).Append("]");
                            first = false;
                        }
                        s.Append("}");
                    }
                }
                catch (Exception ex) { s.Append(", \"src_error\": ").Append(Str(ex.Message)); }
            }
            return s.Append("}").ToString();
        }

        // An expression controller: its meshes with their blend shape names
        // and, per pattern, the closed and open blend shape.
        private static string FbsJson(ILLGAMES.Unity.FBSBase ctrl)
        {
            StringBuilder s = new StringBuilder("{\"patterns\": ").Append(ctrl.GetMaxPtn()).Append(", \"targets\": [");
            var ts = ctrl.FBSTarget;
            for (int i = 0; ts != null && i < ts.Length; i++)
            {
                var t = ts[i];
                s.Append(i == 0 ? "" : ", ").Append("{\"object\": ").Append(Str(t.ObjTarget != null ? t.ObjTarget.name : "")).Append(", \"shapes\": [");
                SkinnedMeshRenderer r = t.GetSkinnedMeshRenderer();
                Mesh m = r != null ? r.sharedMesh : null;
                for (int k = 0; m != null && k < m.blendShapeCount; k++) s.Append(k == 0 ? "" : ", ").Append(Str(m.GetBlendShapeName(k)));
                s.Append("], \"ptn\": [");
                var ps = t.PtnSet;
                for (int k = 0; ps != null && k < ps.Length; k++) s.Append(k == 0 ? "" : ", ").Append("[").Append(ps[k].Close).Append(", ").Append(ps[k].Open).Append("]");
                s.Append("]}");
            }
            return s.Append("]}").ToString();
        }

        private static void ShapeDump(Human human, string file)
        {
            File.WriteAllText(file, "");
            List<Transform> bones = new List<Transform>();
            foreach (Transform t in human.gameObject.GetComponentsInChildren<Transform>(true))
                if (t != null && (t.name.StartsWith("cf_") || t.name.StartsWith("p_cf") || t.name.StartsWith("k_f_") || t.name.StartsWith("a_n_"))) bones.Add(t);
            HumanBody body = human.body; HumanFace face = human.face;
            ILLGAMES.Unity.ShapeInfoBase sb = body.SibBody, sf = face._sibFace;
            int nb = HumanBody.ShapeBodyNum, nf = HumanFace.ShapeFaceNum;
            float[] wasB = new float[nb], wasF = new float[nf];
            StringBuilder s = new StringBuilder("{\n\"body_num\": ").Append(nb).Append(", \"face_num\": ").Append(nf);
            s.Append(",\n\"body_keys\": ").Append(sb.GetKeyCount()).Append(", \"face_keys\": ").Append(sf.GetKeyCount());
            s.Append(",\n\"card_body\": [");
            for (int i = 0; i < nb; i++) { wasB[i] = body.GetShapeBodyValue(i, true, true); s.Append(i == 0 ? "" : ", ").Append(F(wasB[i])); }
            s.Append("],\n\"card_body_shown\": [");
            for (int i = 0; i < nb; i++) s.Append(i == 0 ? "" : ", ").Append(F(body.GetShapeBodyValue(i, false, true)));
            s.Append("],\n\"card_face\": [");
            for (int i = 0; i < nf; i++) { wasF[i] = face.GetShapeFaceValue(i, true); s.Append(i == 0 ? "" : ", ").Append(F(wasF[i])); }
            s.Append("]");
            try
            {
                ILLGAMES.Unity.FaceBlendShape fbs = face.fbsCtrl;
                s.Append(",\n\"fbs\": {\"eyebrow\": ").Append(FbsJson(fbs.EyebrowCtrl)).Append(",\n\"eyes\": ").Append(FbsJson(fbs.EyesCtrl))
                    .Append(",\n\"mouth\": ").Append(FbsJson(fbs.MouthCtrl)).Append("}");
            }
            catch (Exception ex) { s.Append(",\n\"fbs_error\": ").Append(Str(ex.Message)); }
            s.Append(",\n\"card_bones\": ").Append(AllTrs(bones));
            Flush(file, s);
            float[] steps = { 0f, 0.25f, 0.75f, 1f };
            Trs[] card = ReadTrs(bones);
            try
            {
                // Directly in the slider tables.
                for (int i = 0; i < nb; i++) sb.ChangeValue(i, 0.5f);
                for (int i = 0; i < nf; i++) sf.ChangeValue(i, 0.5f);
                sb.Update(); sf.Update();
                Trs[] mid = ReadTrs(bones);
                s.Append(",\n\"mid_bones\": ").Append(AllTrs(bones));
                s.Append(",\n\"mid\": ").Append(Moved(new List<Transform>(), new Trs[0], sb, 200));
                s.Append(",\n\"mid_face\": ").Append(Moved(new List<Transform>(), new Trs[0], sf, 120));
                Flush(file, s);
                s.Append(",\n\"body\": [");
                for (int i = 0; i < nb; i++)
                {
                    s.Append(i == 0 ? "\n[" : ",\n[");
                    for (int k = 0; k < steps.Length; k++)
                    {
                        sb.ChangeValue(i, steps[k]); sb.Update();
                        s.Append(k == 0 ? "" : ", ").Append(Moved(bones, mid, sb, 200));
                    }
                    sb.ChangeValue(i, 0.5f); sb.Update();
                    s.Append("]");
                    Flush(file, s);
                }
                s.Append("],\n\"face\": [");
                for (int i = 0; i < nf; i++)
                {
                    s.Append(i == 0 ? "\n[" : ",\n[");
                    for (int k = 0; k < steps.Length; k++)
                    {
                        sf.ChangeValue(i, steps[k]); sf.Update();
                        s.Append(k == 0 ? "" : ", ").Append(Moved(bones, mid, sf, 120));
                    }
                    sf.ChangeValue(i, 0.5f); sf.Update();
                    s.Append("]");
                    Flush(file, s);
                }
                s.Append("]");
                // Several sliders at once: tells sums from products.
                s.Append(",\n\"mixed\": [");
                uint seed = 12345;
                for (int n = 0; n < 300; n++)
                {
                    s.Append(n == 0 ? "\n{\"values\": [" : ",\n{\"values\": [");
                    for (int i = 0; i < nb; i++)
                    {
                        seed = seed * 1664525u + 1013904223u;
                        float v = n == 0 ? 0f : n == 1 ? 1f : (seed >> 8) / 16777215f;
                        sb.ChangeValue(i, v); s.Append(i == 0 ? "" : ", ").Append(F(v));
                    }
                    s.Append("], \"face_values\": [");
                    for (int i = 0; i < nf; i++)
                    {
                        seed = seed * 1664525u + 1013904223u;
                        float v = n == 0 ? 0f : n == 1 ? 1f : (seed >> 8) / 16777215f;
                        sf.ChangeValue(i, v); s.Append(i == 0 ? "" : ", ").Append(F(v));
                    }
                    sb.Update(); sf.Update();
                    s.Append("], \"body\": ").Append(Moved(bones, mid, sb, 200)).Append(", \"face\": ").Append(Moved(new List<Transform>(), new Trs[0], sf, 120)).Append("}");
                    Flush(file, s);
                }
                s.Append("]");
                // The card's values put into the tables: what differs from
                // the character as the game had it.
                for (int i = 0; i < nb; i++) sb.ChangeValue(i, wasB[i]);
                for (int i = 0; i < nf; i++) sf.ChangeValue(i, wasF[i]);
                sb.Update(); sf.Update();
                s.Append(",\n\"table_card\": ").Append(Moved(bones, card, null, 0));
                // Through the character's own setters (kept values: without
                // them UpdateShapeBodyValue reads the card's again).
                for (int i = 0; i < nb; i++) body.SetShapeBodyValue(i, 0.5f, true);
                for (int i = 0; i < nf; i++) face.SetShapeFaceValue(i, 0.5f);
                body.UpdateShapeBody(); face.UpdateShapeFace();
                Trs[] mid2 = ReadTrs(bones);
                s.Append(",\n\"setter_mid\": ").Append(Moved(bones, mid, null, 0));
                s.Append(",\n\"setter_body\": [");
                for (int i = 0; i < nb; i++)
                {
                    s.Append(i == 0 ? "\n[" : ",\n[");
                    for (int k = 0; k < 2; k++)
                    {
                        body.SetShapeBodyValue(i, k, true); body.UpdateShapeBody();
                        s.Append(k == 0 ? "" : ", ").Append(Moved(bones, mid2, null, 0));
                    }
                    body.SetShapeBodyValue(i, 0.5f, true); body.UpdateShapeBody();
                    s.Append("]");
                }
                s.Append("],\n\"setter_face\": [");
                for (int i = 0; i < nf; i++)
                {
                    s.Append(i == 0 ? "\n[" : ",\n[");
                    for (int k = 0; k < 2; k++)
                    {
                        face.SetShapeFaceValue(i, k); face.UpdateShapeFace();
                        s.Append(k == 0 ? "" : ", ").Append(Moved(bones, mid2, null, 0));
                    }
                    face.SetShapeFaceValue(i, 0.5f); face.UpdateShapeFace();
                    s.Append("]");
                }
                s.Append("]");
            }
            finally
            {
                for (int i = 0; i < nb; i++) body.SetShapeBodyValue(i, wasB[i], true);
                for (int i = 0; i < nf; i++) face.SetShapeFaceValue(i, wasF[i]);
                body.UpdateShapeBody(); face.UpdateShapeFace();
                s.Append("\n}\n");
                Flush(file, s);
            }
        }

        private static void Dump(Human human, string file)
        {
            File.WriteAllText(file, "");
            tracePath = file + ".trace.txt";
            File.WriteAllText(tracePath, "");
            StringBuilder s = new StringBuilder("{\n\"renderers\": [");
            bool first = true;
            if (human != null)
            {
                MaterialPropertyBlock block = new MaterialPropertyBlock();
                foreach (Renderer r in human.gameObject.GetComponentsInChildren<Renderer>(true))
                {
                    if (r == null) continue;
                    s.Append(first ? "\n" : ",\n"); first = false;
                    try { s.Append(RendererJson(r, block)); }
                    catch (Exception ex) { s.Append("{\"error\": ").Append(Str(ex.Message)).Append("}"); }
                }
            }
            s.Append("],\n\"beautify_materials\": [");
            Flush(file, s);
            first = true;
            try
            {
                foreach (UnityEngine.Object o in Resources.FindObjectsOfTypeAll(Il2CppInterop.Runtime.Il2CppType.Of<Material>()))
                {
                    Material m = o != null ? o.TryCast<Material>() : null;
                    if (m == null || m.shader == null || !m.shader.name.Contains("Beautify")) continue;
                    s.Append(first ? "\n" : ",\n"); first = false;
                    s.Append("{\"name\": ").Append(Str(m.name)).Append(", \"shader\": ").Append(Str(m.shader.name)).Append(", \"keywords\": [");
                    bool fk = true;
                    foreach (string k in m.shaderKeywords) { s.Append(fk ? "" : ", ").Append(Str(k)); fk = false; }
                    s.Append("], \"vectors\": {");
                    bool fv = true;
                    foreach (string n in BeautifyNames)
                    {
                        if (!m.HasProperty(n)) continue;
                        s.Append(fv ? "" : ", ").Append(Str(n)).Append(": ").Append(V4(m.GetVector(n))); fv = false;
                    }
                    s.Append("}, \"textures\": {");
                    fv = true;
                    foreach (string n in new[] { "_BloomTex", "_LUTTex", "_OverlayTex", "_BlueNoise", "_FlareTex", "_DoFTex", "_MainTex" })
                    {
                        if (!m.HasProperty(n)) continue;
                        Texture t = m.GetTexture(n);
                        s.Append(fv ? "" : ", ").Append(Str(n)).Append(": ").Append(t != null ? Str(t.name + " " + t.width + "x" + t.height) : "null"); fv = false;
                    }
                    s.Append("}}");
                }
            }
            catch (Exception ex) { s.Append(first ? "" : ", ").Append("{\"error\": ").Append(Str(ex.Message)).Append("}"); }
            s.Append("],\n\"global_vectors\": {");
            Flush(file, s);
            first = true;
            foreach (string n in BeautifyNames) { s.Append(first ? "" : ", ").Append(Str(n)).Append(": ").Append(V4(Shader.GetGlobalVector(n))); first = false; }
            foreach (string n in GlobalVectors) s.Append(", ").Append(Str(n)).Append(": ").Append(V4(Shader.GetGlobalVector(n)));
            s.Append("},\n\"global_keywords\": {");
            first = true;
            foreach (string n in GlobalKeywords) { s.Append(first ? "" : ", ").Append(Str(n)).Append(": ").Append(B(Shader.IsKeywordEnabled(n))); first = false; }
            s.Append("},\n\"global_textures\": {");
            Flush(file, s);
            first = true;
            foreach (string n in GlobalTextures)
            {
                Texture t = Shader.GetGlobalTexture(n);
                s.Append(first ? "" : ", ").Append(Str(n)).Append(": ").Append(t != null ? Str(t.name + " " + t.width + "x" + t.height + " " + t.graphicsFormat) : "null"); first = false;
            }
            Flush(file, s);
            s.Append("},\n\"quality\": {\"shadows\": ").Append(Str(QualitySettings.shadows.ToString()));
            s.Append(", \"shadow_distance\": ").Append(F(QualitySettings.shadowDistance));
            s.Append(", \"pixel_lights\": ").Append(QualitySettings.pixelLightCount);
            s.Append(", \"skin_weights\": ").Append(Str(QualitySettings.skinWeights.ToString()));
            s.Append(", \"color_space\": ").Append(Str(QualitySettings.activeColorSpace.ToString())).Append("},\n\"reflection_probes\": [");
            first = true;
            try
            {
                foreach (UnityEngine.Object o in UnityEngine.Object.FindObjectsOfType(Il2CppInterop.Runtime.Il2CppType.Of<ReflectionProbe>()))
                {
                    ReflectionProbe p = o != null ? o.TryCast<ReflectionProbe>() : null;
                    if (p == null) continue;
                    s.Append(first ? "" : ", ").Append("{\"name\": ").Append(Str(p.name)).Append(", \"mode\": ").Append(Str(p.mode.ToString()));
                    s.Append(", \"intensity\": ").Append(F(p.intensity)).Append(", \"size\": ").Append(V(p.size)).Append(", \"importance\": ").Append(p.importance).Append("}");
                    first = false;
                }
            }
            catch (Exception ex) { s.Append("{\"error\": ").Append(Str(ex.Message)).Append("}"); }
            s.Append("],\n\"light_probes\": ").Append(LightmapSettings.lightProbes != null ? LightmapSettings.lightProbes.count : 0);
            s.Append(",\n\"urp_asset\": ");
            Flush(file, s);
            try { s.Append(Reflect(UniversalRenderPipeline.asset, 6, new HashSet<IntPtr>())); }
            catch (Exception ex) { s.Append("{\"error\": ").Append(Str(ex.Message)).Append("}"); }
            s.Append("\n}\n");
            Flush(file, s);
        }

        private static string tracePath;
        private static void Flush(string file, StringBuilder s) { File.AppendAllText(file, s.ToString(), new UTF8Encoding(false)); s.Clear(); }
        private static void Trace(string text) { if (tracePath != null) File.AppendAllText(tracePath, text + "\n"); }

        private static string RendererJson(Renderer r, MaterialPropertyBlock block)
        {
            StringBuilder s = new StringBuilder();
            string path = r.name;
            Transform up = r.transform.parent;
            for (int i = 0; i < 3 && up != null; i++, up = up.parent) path = up.name + "/" + path;
            s.Append("{\"path\": ").Append(Str(path)).Append(", \"type\": ").Append(Str(r.GetIl2CppType().Name));
            s.Append(", \"active\": ").Append(B(r.gameObject.activeInHierarchy)).Append(", \"enabled\": ").Append(B(r.enabled));
            s.Append(", \"layer\": ").Append(r.gameObject.layer).Append(", \"cast_shadows\": ").Append(Str(r.shadowCastingMode.ToString()));
            s.Append(", \"receive_shadows\": ").Append(B(r.receiveShadows)).Append(", \"rendering_layers\": ").Append(r.renderingLayerMask);
            s.Append(", \"sorting_order\": ").Append(r.sortingOrder).Append(", \"priority\": ").Append(r.rendererPriority);
            s.Append(", \"probe_usage\": ").Append(Str(r.lightProbeUsage.ToString())).Append(", \"reflection_probes\": ").Append(Str(r.reflectionProbeUsage.ToString()));
            if (r.HasPropertyBlock())
            {
                r.GetPropertyBlock(block);
                s.Append(", \"block\": {");
                bool fb = true;
                foreach (string n in new[] { "_Shadow_power", "_Line_width", "_Line_power", "_LineWidth" })
                    if (block.HasFloat(n)) { s.Append(fb ? "" : ", ").Append(Str(n)).Append(": ").Append(F(block.GetFloat(n))); fb = false; }
                if (block.HasTexture("_Lamp")) { Texture t = block.GetTexture("_Lamp"); s.Append(fb ? "" : ", ").Append("\"_Lamp\": ").Append(Str(t != null ? t.name : "")); }
                s.Append("}");
            }
            s.Append(", \"materials\": [");
            bool first = true;
            foreach (Material m in r.sharedMaterials)
            {
                s.Append(first ? "" : ", "); first = false;
                if (m == null) { s.Append("null"); continue; }
                Shader sh = m.shader;
                s.Append("{\"name\": ").Append(Str(m.name)).Append(", \"shader\": ").Append(Str(sh != null ? sh.name : "")).Append(", \"queue\": ").Append(m.renderQueue);
                s.Append(", \"keywords\": [");
                bool fk = true;
                foreach (string k in m.shaderKeywords) { s.Append(fk ? "" : ", ").Append(Str(k)); fk = false; }
                s.Append("], \"passes_off\": [");
                fk = true;
                foreach (string pass in PassNames)
                    if (!m.GetShaderPassEnabled(pass)) { s.Append(fk ? "" : ", ").Append(Str(pass)); fk = false; }
                s.Append("], \"props\": {");
                bool fp = true;
                int count = sh != null ? sh.GetPropertyCount() : 0;
                for (int i = 0; i < count; i++)
                {
                    string n = sh.GetPropertyName(i);
                    string v;
                    try
                    {
                        switch (sh.GetPropertyType(i))
                        {
                            case ShaderPropertyType.Color: v = C(m.GetColor(n)); break;
                            case ShaderPropertyType.Vector: v = V4(m.GetVector(n)); break;
                            case ShaderPropertyType.Texture:
                                Texture t = m.GetTexture(n);
                                Vector2 sc = m.GetTextureScale(n), of = m.GetTextureOffset(n);
                                v = t != null ? Str(t.name + " " + t.width + "x" + t.height + (sc != Vector2.one || of != Vector2.zero ? " st " + F(sc.x) + "," + F(sc.y) + "," + F(of.x) + "," + F(of.y) : "")) : "null";
                                break;
                            default: v = F(m.GetFloat(n)); break;
                        }
                    }
                    catch (Exception) { v = "\"?\""; }
                    s.Append(fp ? "" : ", ").Append(Str(n)).Append(": ").Append(v); fp = false;
                }
                s.Append("}}");
            }
            return s.Append("]}").ToString();
        }

        // A serialized object's fields by reflection, a few levels deep:
        // numbers, enums and strings as values, Unity objects by name unless
        // they are renderer data, renderer features or settings.
        private static string Reflect(Il2CppSystem.Object o, int depth, HashSet<IntPtr> seen)
        {
            if (o == null) return "null";
            Il2CppType type = o.GetIl2CppType();
            string full = type.FullName ?? "";
            Trace("  value of " + full);
            try
            {
                switch (full)
                {
                    case "System.Single": return F(o.Unbox<float>());
                    case "System.Int32": return o.Unbox<int>().ToString(CultureInfo.InvariantCulture);
                    case "System.UInt32": return o.Unbox<uint>().ToString(CultureInfo.InvariantCulture);
                    case "System.Boolean": return B(o.Unbox<bool>());
                    case "System.String": return Str(o.ToString());
                }
            }
            catch (Exception) { return Str(o.ToString()); }
            if (type.IsPrimitive || type.IsEnum) return Str(o.ToString());
            if (full.StartsWith("System.") && !type.IsArray && !full.StartsWith("System.Collections.Generic.List")) return Str(full);
            if (depth <= 0) return Str("(" + type.Name + ")");
            if (type.IsArray)
            {
                Il2CppSystem.Array a = o.TryCast<Il2CppSystem.Array>();
                StringBuilder sa = new StringBuilder("[");
                for (int i = 0; a != null && i < a.Length && i < 24; i++) sa.Append(i == 0 ? "" : ", ").Append(Reflect(a.GetValue(i), depth - 1, seen));
                return sa.Append("]").ToString();
            }
            if (full.StartsWith("System.Collections.Generic.List"))
            {
                Il2CppSystem.Reflection.MethodInfo toArray = type.GetMethod("ToArray");
                return toArray != null ? Reflect(toArray.Invoke(o, null), depth, seen) : Str("(list)");
            }
            UnityEngine.Object uo = o.TryCast<UnityEngine.Object>();
            if (uo != null)
            {
                bool open = type.Name.Contains("RendererData") || type.Name.Contains("Feature") || type.Name.Contains("PipelineAsset") || type.Name.Contains("RenderObjects");
                if (!open || !seen.Add(uo.Pointer)) return Str(uo.name + " (" + type.Name + ")");
            }
            StringBuilder s = new StringBuilder("{\"_type\": ").Append(Str(type.Name));
            if (uo != null) s.Append(", \"_name\": ").Append(Str(uo.name));
            for (Il2CppType t = type; t != null; t = t.BaseType)
            {
                string tn = t.FullName ?? "";
                if (tn == "System.Object" || tn == "System.ValueType" || tn == "UnityEngine.Object" || tn == "UnityEngine.ScriptableObject" || tn == "UnityEngine.MonoBehaviour") break;
                foreach (Il2CppSystem.Reflection.FieldInfo field in t.GetFields(Il2CppFlags.Public | Il2CppFlags.NonPublic | Il2CppFlags.Instance | Il2CppFlags.DeclaredOnly))
                {
                    string v;
                    Il2CppType ft = field.FieldType;
                    string fn = ft != null ? (ft.FullName ?? ft.Name ?? "") : "";
                    Trace(type.Name + "." + field.Name + " : " + fn);
                    if (ft == null || ft.IsPointer || ft.IsByRef || fn.Contains("Native") || fn.Contains("Action") || fn.Contains("Func`") || fn.Contains("Delegate") || fn.Contains("Dictionary") || fn.Contains("ProfilingSampler") || fn.Contains("RTHandle") || fn.Contains("Pass") || fn.Contains("Material") && !fn.Contains("Settings"))
                    {
                        s.Append(", ").Append(Str(field.Name)).Append(": ").Append(Str("(skipped " + fn + ")"));
                        continue;
                    }
                    try { v = Reflect(field.GetValue(o), depth - 1, seen); }
                    catch (Exception ex) { v = Str("? " + ex.Message); }
                    s.Append(", ").Append(Str(field.Name)).Append(": ").Append(v);
                }
            }
            return s.Append("}").ToString();
        }

        // The top-level names match tools/reference-capture where the meaning
        // is the same (card, size, camera, views, lights, globals).
        private static string Describe(Camera cam, UniversalAdditionalCameraData data, Case c, Light key, int msaa)
        {
            StringBuilder s = new StringBuilder("{\n");
            UniversalRenderPipelineAsset asset = UniversalRenderPipeline.asset;
            s.Append("\"game\": \"aicomi\", \"scene\": ").Append(Str(SceneManager.GetActiveScene().name));
            s.Append(", \"unity\": ").Append(Str(Application.unityVersion)).Append(",\n");
            s.Append("\"card\": ").Append(Str(c.Card ?? "")).Append(", \"label\": ").Append(Str(c.Label)).Append(", \"size\": [").Append(c.Width).Append(", ").Append(c.Height).Append("],\n");
            s.Append("\"camera\": {\"name\": ").Append(Str(cam.name)).Append(", \"fov\": ").Append(F(cam.fieldOfView));
            s.Append(", \"aspect\": ").Append(F((float)c.Width / c.Height));
            s.Append(", \"near\": ").Append(F(cam.nearClipPlane)).Append(", \"far\": ").Append(F(cam.farClipPlane));
            s.Append(", \"hdr\": ").Append(B(cam.allowHDR)).Append(", \"background\": ").Append(C(cam.backgroundColor));
            s.Append(", \"clear\": ").Append(Str(cam.clearFlags.ToString())).Append(", \"culling_mask\": ").Append(cam.cullingMask);
            s.Append(", \"post_processing\": ").Append(B(data.renderPostProcessing));
            s.Append(", \"antialiasing\": ").Append(Str(data.antialiasing.ToString()));
            s.Append(", \"volume_mask\": ").Append(data.volumeLayerMask.value).Append("},\n");
            s.Append("\"views\": [");
            bool firstView = true;
            foreach (View v in c.Views)
            {
                if (!v.Placed) continue;
                s.Append(firstView ? "\n" : ",\n").Append("{\"name\": ").Append(Str(v.Name)).Append(", \"kind\": ").Append(Str(v.Kind));
                s.Append(", \"position\": ").Append(V(v.Position)).Append(", \"rotation\": ").Append(Q(v.Rotation)).Append(", \"fov\": ").Append(F(v.Fov));
                s.Append(", \"distance\": ").Append(F(v.Distance)).Append(", \"size\": [").Append(c.Width).Append(", ").Append(c.Height).Append("]");
                if (v.Kind == "zoom") s.Append(", \"bone\": ").Append(Str(v.Bone)).Append(", \"half\": ").Append(F(v.Half)).Append(", \"yaw\": ").Append(F(v.Yaw)).Append(", \"pitch\": ").Append(F(v.Pitch));
                if (v.Kind == "cam") s.Append(", \"to\": ").Append(V(v.To));
                if (v.HasLight) s.Append(", \"light_direction\": ").Append(V(v.LightDir));
                // Unity's matrices for this picture's aspect, rows first.
                s.Append(", \"world_to_camera\": ").Append(M(v.WorldToCamera)).Append(", \"projection\": ").Append(M(v.Projection)).Append("}");
                firstView = false;
            }
            s.Append("],\n");
            s.Append(Conditions(cam, data, c, key)).Append(",\n");
            s.Append("\"urp\": {\"draw_format\": ").Append(Str(DrawFormat.ToString())).Append(", \"msaa\": ").Append(msaa).Append(", \"pipeline_msaa\": ").Append(asset.msaaSampleCount).Append(", \"render_scale\": ").Append(F(asset.renderScale));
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
            Vector3 chest = Vector3.up;
            if (Human._list.Count > 0 && Human._list[0].body != null && Human._list[0].body.rendBody != null) chest = Human._list[0].body.rendBody.bounds.center;
            foreach (Light l in FindObjectsOfType<Light>())
            {
                if (!l.isActiveAndEnabled) continue;
                s.Append(first ? "\n" : ",\n").Append(LightJson(l, key, chest));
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
            s.Append(", \"fog_density\": ").Append(F(RenderSettings.fogDensity)).Append(", \"fog_mode\": ").Append(Str(RenderSettings.fogMode.ToString()));
            s.Append(", \"reflection_mode\": ").Append(Str(RenderSettings.defaultReflectionMode.ToString())).Append("},\n");
            if (OnMap) s.Append(MapJson(cam, chest)).Append(",\n");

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
            // On a stacked map picture: the character camera's blend.
            s.Append("],\n\"volume_stack\": ").Append(rigLive ? StackJson(rigChara, rigChara.GetUniversalAdditionalCameraData()) : StackJson(cam, data));
            s.Append(",\n\"characters\": [");
            for (int i = 0; i < Human._list.Count; i++)
            {
                s.Append(i == 0 ? "\n" : ",\n").Append(Character(Human._list[i]));
            }
            s.Append("]\n}\n");
            return s.ToString();
        }

        // One light. reaches_character: its mask has the characters' layer
        // and, for point and spot lights, the character's chest is in range
        // (the spot cone is not tested).
        private static string LightJson(Light l, Light key, Vector3 chest)
        {
            StringBuilder s = new StringBuilder();
            float distance = (l.transform.position - chest).magnitude;
            bool layer = (l.cullingMask & (1 << CharaLayer)) != 0;
            s.Append("{\"name\": ").Append(Str(l.name)).Append(", \"type\": ").Append(Str(l.type.ToString()));
            s.Append(", \"key\": ").Append(B(l == key)).Append(", \"color\": ").Append(C(l.color)).Append(", \"intensity\": ").Append(F(l.intensity));
            s.Append(", \"direction\": ").Append(V(l.transform.forward)).Append(", \"position\": ").Append(V(l.transform.position));
            s.Append(", \"shadows\": ").Append(Str(l.shadows.ToString())).Append(", \"shadow_strength\": ").Append(F(l.shadowStrength));
            s.Append(", \"shadow_bias\": ").Append(F(l.shadowBias)).Append(", \"shadow_normal_bias\": ").Append(F(l.shadowNormalBias));
            s.Append(", \"culling_mask\": ").Append(l.cullingMask).Append(", \"range\": ").Append(F(l.range)).Append(", \"spot_angle\": ").Append(F(l.spotAngle));
            s.Append(", \"distance_to_character\": ").Append(F(distance));
            s.Append(", \"reaches_character\": ").Append(B(layer && (l.type == LightType.Directional || distance <= l.range)));
            s.Append(", \"parent\": ").Append(Str(l.transform.parent != null ? l.transform.parent.name : "")).Append(", \"path\": ").Append(Str(PathOf(l.transform))).Append("}");
            return s.ToString();
        }

        private static string PathOf(Transform t)
        {
            string path = "";
            for (int n = 0; t != null && n < 12; t = t.parent, n++) path = "/" + t.name + path;
            return path;
        }

        // The map the character stands on, as Manager.Environment and
        // AC.EnvironmentComponent hold it.
        private static string MapJson(Camera cam, Vector3 chest)
        {
            StringBuilder s = new StringBuilder("\"map\": {");
            global::AC.EnvironmentComponent e = Env.Entity;
            Env.Content content = Env._contents != null ? Env._contents.GetValueOrDefault(mapId) : null;
            s.Append("\"id\": ").Append(mapId).Append(", \"current_id\": ").Append(Env.CurrentID);
            if (content != null) s.Append(", \"name_us\": ").Append(Str(content.NameUS)).Append(", \"name\": ").Append(Str(content.Name)).Append(", \"scene\": ").Append(Bundle(content.MainAB)).Append(", \"outdoor\": ").Append(B(content.IsOutdoor));
            s.Append(", \"loaded_scene\": ").Append(Str(e.gameObject.scene.name)).Append(", \"loader\": \"Manager.Environment.Load from the character maker\"");
            s.Append(", \"time_zone\": ").Append(mapZone).Append(", \"time_zone_name\": ").Append(Str(((global::AC.User.TimeZones)mapZone).ToString()));
            s.Append(", \"time_zone_asked\": ").Append(Str(mapZoneAsked)).Append(", \"entity_time_zone\": ").Append(e.TimeZone);
            s.Append(", \"mode\": ").Append(Env.Mode);
            s.Append(",\n").Append(RigJson(shootWarm));
            s.Append(", \"character_at\": ").Append(V(Human._list.Count > 0 ? Human._list[0].transform.position : Vector3.zero));
            s.Append(", \"camera_mask\": ").Append(cam.cullingMask).Append(", \"camera_mask_source\": \"level8 ExploreScene Camera\"");
            s.Append(", \"maker_light\": ");
            if (makerLight != null) s.Append("{\"name\": ").Append(Str(makerLight.name)).Append(", \"enabled\": ").Append(B(makerLight.enabled)).Append("}");
            else s.Append("null");

            // The camera-bound character light.
            global::AC.TimeZoneOfLight cl = Env.CameraLight;
            var lights = Env._cameraLightBundles;
            s.Append(",\n\"camera_light\": ");
            if (cl == null) s.Append("null");
            else
            {
                s.Append("{\"name\": ").Append(Str(cl.name)).Append(", \"bundle\": ").Append(lights != null && lights.ContainsKey(mapId) ? Bundle(lights.GetValueOrDefault(mapId)) : "null");
                s.Append(", \"target\": ").Append(Str(cl.Target != null ? PathOf(cl.Target) : "")).Append(", \"position\": ").Append(V(cl.transform.position)).Append(", \"rotation\": ").Append(Q(cl.transform.rotation));
                s.Append(", \"is_sun\": ").Append(B(cl.CurrentLight != null && cl.CurrentLight == RenderSettings.sun)).Append(", \"time_zones\": [");
                var roots = cl._rootTimeZones;
                for (int i = 0; roots != null && i < roots.Length; i++)
                {
                    GameObject root = roots[i];
                    Light l = root != null ? root.GetComponentInChildren<Light>(true) : null;
                    s.Append(i == 0 ? "" : ", ").Append("{\"name\": ").Append(Str(root != null ? root.name : "")).Append(", \"active\": ").Append(B(root != null && root.activeInHierarchy));
                    if (l != null) s.Append(", \"color\": ").Append(C(l.color)).Append(", \"intensity\": ").Append(F(l.intensity)).Append(", \"culling_mask\": ").Append(l.cullingMask).Append(", \"local_direction\": ").Append(V(l.transform.localRotation * Vector3.forward));
                    s.Append("}");
                }
                s.Append("], \"light\": ").Append(cl.CurrentLight != null ? LightJson(cl.CurrentLight, null, chest) : "null").Append("}");
            }

            // The map's own key light per time zone and its layer masks.
            // ChangeCullingMode(mode) gives the active one override_layers[mode],
            // or its own mask back for -1.
            global::AC.EnvironmentLight active = e.LightComponent;
            s.Append(",\n\"culling_mode\": ").Append(mapCull).Append(", \"map_key_light\": ");
            s.Append(active != null && active.Light != null ? LightJson(active.Light, null, chest) : "null").Append(", \"time_zone_lights\": [");
            var zones = e._timeZoneLights;
            for (int i = 0; zones != null && i < zones.Length; i++)
            {
                global::AC.EnvironmentLight el = zones[i];
                s.Append(i == 0 ? "\n" : ",\n");
                if (el == null) { s.Append("null"); continue; }
                s.Append("{\"path\": ").Append(Str(PathOf(el.transform))).Append(", \"active\": ").Append(B(el.gameObject.activeInHierarchy)).Append(", \"override_layers\": [");
                var layers = el._overrideLayers;
                for (int k = 0; layers != null && k < layers.Length; k++) s.Append(k == 0 ? "" : ", ").Append(layers[k].value);
                s.Append("], \"original_mask\": ");
                // Unset until the light's Start has run.
                string own = "null";
                try { var original = el._originalLightCullingMask; if (original != null && original.HasValue) own = original.Value.ToString(CultureInfo.InvariantCulture); }
                catch (Exception) { }
                s.Append(own);
                Light l = el.Light;
                s.Append(", \"light\": ").Append(l != null ? LightJson(l, null, chest) : "null").Append("}");
            }
            s.Append("],\n\"layer_names\": {");
            bool first = true;
            for (int i = 0; i < 32; i++)
            {
                string layer = LayerMask.LayerToName(i);
                if (string.IsNullOrEmpty(layer)) continue;
                s.Append(first ? "" : ", ").Append("\"").Append(i).Append("\": ").Append(Str(layer));
                first = false;
            }
            s.Append("},\n\"fog\": {\"on\": ").Append(B(RenderSettings.fog)).Append(", \"mode\": ").Append(Str(RenderSettings.fogMode.ToString())).Append(", \"color\": ").Append(C(RenderSettings.fogColor));
            s.Append(", \"density\": ").Append(F(RenderSettings.fogDensity)).Append(", \"densities_per_time_zone\": [");
            var densities = e._fogDensities;
            for (int i = 0; densities != null && i < densities.Length; i++) s.Append(i == 0 ? "" : ", ").Append(F(densities[i]));
            s.Append("]},\n\"depth_of_field\": {\"asked\": ").Append(B(mapDof)).Append(", \"game_setting\": ").Append(B(Manager.Config.GraphicData != null && Manager.Config.GraphicData.DepthOfField));
            s.Append(", \"map_profile\": ").Append(B(mapDof)).Append(", \"values\": \"volume_stack, Beautify depthOfField*\", \"conversation\": ").Append(ConversationDof.Replace("\"applied\": false", "\"applied\": " + B(rigLive))).Append("},\n\"volumes\": [");
            var volumes = e._volumes;
            for (int i = 0; volumes != null && i < volumes.Count; i++)
            {
                Volume v = volumes[i];
                s.Append(i == 0 ? "" : ", ").Append(v != null ? "{\"name\": " + Str(v.name) + ", \"profile\": " + Str(v.profileRef != null ? v.profileRef.name : "") + ", \"priority\": " + F(v.priority) + ", \"layer\": " + v.gameObject.layer + "}" : "null");
            }
            s.Append("],\n\"reflection_probes\": [");
            first = true;
            foreach (ReflectionProbe p in FindObjectsOfType<ReflectionProbe>())
            {
                if (!p.isActiveAndEnabled) continue;
                s.Append(first ? "\n" : ",\n").Append("{\"path\": ").Append(Str(PathOf(p.transform))).Append(", \"mode\": ").Append(Str(p.mode.ToString()));
                s.Append(", \"intensity\": ").Append(F(p.intensity)).Append(", \"box_projection\": ").Append(B(p.boxProjection)).Append(", \"importance\": ").Append(p.importance);
                s.Append(", \"blend_distance\": ").Append(F(p.blendDistance)).Append(", \"position\": ").Append(V(p.transform.position)).Append(", \"center\": ").Append(V(p.center)).Append(", \"size\": ").Append(V(p.size));
                s.Append(", \"culling_mask\": ").Append(p.cullingMask).Append(", \"texture\": ").Append(Str(p.texture != null ? p.texture.name : ""));
                s.Append(", \"contains_character\": ").Append(B(p.bounds.Contains(chest))).Append("}");
                first = false;
            }
            return s.Append("]}").ToString();
        }

        // How the picture was taken: what was fixed, and what was only
        // recorded because the plugin cannot control it.
        private static string Conditions(Camera cam, UniversalAdditionalCameraData data, Case c, Light key)
        {
            StringBuilder s = new StringBuilder("\"conditions\": {");
            s.Append("\"autopilot\": ").Append(B(autopilot));
            s.Append(", \"picture\": {\"format\": \"png\", \"bits\": 8, \"color_space\": \"sRGB\", \"rendered_at\": [").Append(c.Width).Append(", ").Append(c.Height);
            s.Append("], \"scaled\": false, \"screen\": [").Append(Screen.width).Append(", ").Append(Screen.height).Append("]}");
            s.Append(", \"light_mode\": ").Append(Str(c.HasLight ? "fixed_world" : OnMap ? "map_camera_light" : "maker_camera_light"));
            s.Append(", \"maker_light_off\": ").Append(B(makerLight != null && !makerLight.enabled));
            s.Append(", \"key_light\": ").Append(Str(key != null ? key.name : ""));
            s.Append(", \"backdrop\": ").Append(Str(OnMap ? "map" : c.HasBg ? "solid " + C(new Color(c.Bg.x, c.Bg.y, c.Bg.z, 1f)) : (c.KeepUi ? "maker backdrop (UI layer kept)" : "camera clear " + cam.clearFlags)));
            s.Append(", \"ui_layer_hidden\": ").Append(B(!c.KeepUi));
            s.Append(", \"dithering\": ").Append(B(!c.NoDither && data.dithering)).Append(", \"frozen\": ").Append(Str(!c.Freeze ? "no" : c.FreezeTime ? "physics and time" : "physics")).Append(", \"waited_frames\": ").Append(c.WaitedFrames).Append(", \"waited_seconds\": ").Append(F(c.WaitedSeconds)).Append(", \"pose\": ").Append(c.Pose).Append(", \"pose_time\": ").Append(F(c.Time));
            HumanCustom maker = SingletonInitializer<HumanCustom>._instance;
            s.Append(", \"pose_restarted\": ").Append(B(c.PoseReloaded)).Append(", \"capture_framerate\": ").Append(Time.captureFramerate);
            s.Append(", \"anime_paused\": ").Append(B(maker != null && maker.IsAnimePause));
            s.Append(", \"wet\": [").Append(F(c.Wet[0])).Append(", ").Append(F(c.Wet[1])).Append("], \"time\": ").Append(F(Time.time));
            s.Append(", \"look\": ").Append(c.Look != null ? "[" + string.Join(", ", c.Look) + "]" : "null");
            s.Append(", \"face\": ").Append(c.Face != null ? "[" + string.Join(", ", c.Face) + "]" : "null");
            s.Append(", \"texture_streaming\": ").Append(B(QualitySettings.streamingMipmapsActive));
            s.Append(", \"streaming_force_full\": ").Append(B(Texture.streamingTextureForceLoadAll));
            // Unity's quality level and URP's upscaling.
            UniversalRenderPipelineAsset asset = UniversalRenderPipeline.asset;
            s.Append(", \"quality\": {\"level\": ").Append(QualitySettings.GetQualityLevel()).Append(", \"name\": ").Append(Str(QualitySettings.names[QualitySettings.GetQualityLevel()]));
            s.Append(", \"anti_aliasing\": ").Append(QualitySettings.antiAliasing).Append(", \"anisotropic\": ").Append(Str(QualitySettings.anisotropicFiltering.ToString()));
            s.Append(", \"lod_bias\": ").Append(F(QualitySettings.lodBias)).Append(", \"texture_limit\": ").Append(QualitySettings.globalTextureMipmapLimit);
            s.Append(", \"urp_upscaling\": ").Append(Str(asset.upscalingFilter.ToString())).Append(", \"urp_render_scale\": ").Append(F(asset.renderScale));
            s.Append(", \"urp_shadow_resolution\": ").Append(asset.mainLightShadowmapResolution).Append(", \"camera_aa\": ").Append(Str(data.antialiasing.ToString())).Append("}");
            // The game's own graphics settings (config.xml), as in use.
            var g = Manager.Config.GraphicData;
            if (g != null)
            {
                s.Append(", \"game_graphics\": {\"quality\": ").Append(g.Quality).Append(", \"antialiasing\": ").Append(g.Antialiasing);
                s.Append(", \"bloom\": ").Append(B(g.Bloom)).Append(", \"depth_of_field\": ").Append(B(g.DepthOfField)).Append(", \"vignette\": ").Append(B(g.Vignette));
                s.Append(", \"ssao\": ").Append(B(g.SSAO)).Append(", \"fog\": ").Append(B(g.Fog)).Append(", \"shield\": ").Append(B(g.Shield));
                s.Append(", \"fixed_by_autopilot\": ").Append(B(savedEffects != null)).Append("}");
            }
            // Anything that could draw on top of the 3D view: cameras stacked
            // on this one and canvases drawn by it. Screen overlay canvases,
            // the cursor and IMGUI (FPS counter, plugin windows) never reach
            // a camera's own render target.
            s.Append(", \"camera_stack\": [");
            bool first = true;
            if (data.cameraStack != null)
                foreach (Camera stacked in data.cameraStack)
                {
                    if (stacked == null) continue;
                    s.Append(first ? "" : ", ").Append("{\"name\": ").Append(Str(stacked.name)).Append(", \"culling_mask\": ").Append(stacked.cullingMask);
                    s.Append(", \"drawn\": ").Append(B(stacked.enabled)).Append("}");
                    first = false;
                }
            s.Append("], \"canvases_in_view\": [");
            first = true;
            foreach (Canvas canvas in FindObjectsOfType<Canvas>())
            {
                if (!canvas.isActiveAndEnabled || canvas.renderMode == RenderMode.ScreenSpaceOverlay) continue;
                bool drawn = canvas.renderMode == RenderMode.WorldSpace || canvas.worldCamera == cam;
                if (!drawn || (cam.cullingMask & (1 << canvas.gameObject.layer)) == 0) continue;
                s.Append(first ? "" : ", ").Append(Str(canvas.name));
                first = false;
            }
            return s.Append("]}").ToString();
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
            s.Append(", \"look_eyes\": ").Append(h.face.GetLookEyesPtn()).Append(", \"look_neck\": ").Append(h.face.GetLookNeckPtn());
            s.Append(", \"blink\": ").Append(B(h.face.GetEyesBlinkFlag())).Append(", \"eyes_shaking\": ").Append(B(h.face.GetEyesShaking()));
            if (h.face.eyeLookCtrl != null)
                s.Append(", \"eye_micro_saccade\": ").Append(B(h.face.eyeLookCtrl.MicroSaccade)).Append(", \"eye_target\": ").Append(Str(h.face.eyeLookCtrl.Target != null ? h.face.eyeLookCtrl.Target.name : ""));
            if (h.face.neckLookCtrl != null)
                s.Append(", \"neck_target\": ").Append(Str(h.face.neckLookCtrl.Target != null ? h.face.neckLookCtrl.Target.name : ""));
            // Where the head and neck were, to tell head movement apart from
            // hair and clothes movement between captures.
            Transform skeleton = h.body != null && h.body._objBone != null ? h.body._objBone.transform : null;
            foreach (string boneName in new[] { "cf_J_Neck", "cf_J_Head" })
            {
                Transform bone = skeleton != null ? FindBone(skeleton, boneName) : null;
                if (bone != null) s.Append(", ").Append(Str(bone.name)).Append(": {\"position\": ").Append(V(bone.position)).Append(", \"rotation\": ").Append(Q(bone.rotation)).Append("}");
            }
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
        private static string M(Matrix4x4 m)
        {
            StringBuilder s = new StringBuilder("[");
            for (int r = 0; r < 4; r++)
            {
                Vector4 row = m.GetRow(r);
                s.Append(r > 0 ? ", " : "").Append(F(row.x)).Append(", ").Append(F(row.y)).Append(", ").Append(F(row.z)).Append(", ").Append(F(row.w));
            }
            return s.Append("]").ToString();
        }
        private static string Q(Quaternion q) { return "[" + F(q.x) + ", " + F(q.y) + ", " + F(q.z) + ", " + F(q.w) + "]"; }
        private static string C(Color c) { return "[" + F(c.r) + ", " + F(c.g) + ", " + F(c.b) + ", " + F(c.a) + "]"; }
        private static string Str(string v) { return "\"" + (v ?? "").Replace("\\", "\\\\").Replace("\"", "\\\"").Replace("\n", " ") + "\""; }
    }
}
