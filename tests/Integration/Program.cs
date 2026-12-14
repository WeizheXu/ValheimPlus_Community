using System.Reflection;

using UnityEngine;
using ValheimPlus.GameClasses;

// Exercise the built plugin's managed code with real Unity Color and EnvSetup types.
// This does not boot Unity and cannot test Harmony patch installation or networking.
var patch = typeof(EnvMan_SetEnv_Patch);
var transform = patch.GetMethod("ApplyBrightnessModifier", BindingFlags.Static | BindingFlags.NonPublic)!;
var restore = patch.GetMethod("Finalizer", BindingFlags.Static | BindingFlags.NonPublic)!;
Color Apply(Color c, float m) => (Color)transform.Invoke(null, new object[] { c, m })!;
void Check(bool condition, string name)
{
    if (!condition) throw new Exception("FAIL: " + name);
    System.Console.WriteLine("PASS: " + name);
}
bool Same(Color a, Color b) => a.r == b.r && a.g == b.g && a.b == b.b && a.a == b.a;
var hdr = new Color(2f, 0.5f, 0.25f, 0.3f);
Check(Same(Apply(hdr, 0f), hdr), "zero brightness preserves HDR and alpha exactly");
Check(Same(Apply(hdr, float.NaN), hdr), "NaN setting leaves color unchanged");
Check(Same(Apply(hdr, float.PositiveInfinity), hdr), "infinite setting leaves color unchanged");
var dark = new Color(0.1f, 0.1f, 0.1f, 0.3f);
var bright = Apply(dark, 5f);
Check(bright.r > 0.20f && bright.r < 0.21f, "setting 5 gives approximately twice the brightness");
Check(bright.a == dark.a, "brightness preserves alpha");
Check(Math.Abs(Apply(bright, -5f).r - dark.r) < 0.00001f, "negative brightness reverses unsaturated brightening");
Check(Apply(new Color(0f, 0f, 0f, 1f), float.MaxValue).r == 0f, "extreme brightening keeps black finite");
Check(Apply(dark, float.MaxValue).r == 1f, "extreme brightening saturates finite colors");
Check(Apply(dark, -float.MaxValue).r == 0f, "extreme darkening reaches black");

var env = new EnvSetup();
var saved = new EnvMan_SetEnv_Patch.NightColors { Saved = true, Ambient = dark, Fog = hdr, FogSun = bright, Sun = dark };
for (int i = 0; i < 9000; i++)
{
    env.m_ambColorNight = Apply(saved.Ambient, 5f);
    env.m_fogColorNight = Apply(saved.Fog, 5f);
    env.m_fogColorSunNight = Apply(saved.FogSun, 5f);
    env.m_sunColorNight = Apply(saved.Sun, 5f);
    restore.Invoke(null, new object[] { env, saved });
    CheckRestored();
}
System.Console.WriteLine("PASS: finalizer restores all four shared colors across 9000 updates");
void CheckRestored()
{
    if (!Same(env.m_ambColorNight, saved.Ambient) || !Same(env.m_fogColorNight, saved.Fog) ||
        !Same(env.m_fogColorSunNight, saved.FogSun) || !Same(env.m_sunColorNight, saved.Sun))
        throw new Exception("Shared environment colors drifted.");
}
restore.Invoke(null, new object[] { env, default(EnvMan_SetEnv_Patch.NightColors) });
CheckRestored();
System.Console.WriteLine("PASS: inactive finalizer leaves colors unchanged");

foreach (var (type, method) in new (Type, string)[] {
    (typeof(GameCamera), "UpdateCameraShake"), (typeof(CraftingStation), "GetExtensions"),
    (typeof(CraftingStation), "Start"), (typeof(EnvMan), "SetEnv"),
    (typeof(CookingStation), "Awake"), (typeof(CookingStation), "UpdateCooking"),
    (typeof(CookingStation), "UpdateFuel"), (typeof(Smelter), "UpdateSmelter") })
    Check(type.GetMethods(BindingFlags.Public | BindingFlags.NonPublic | BindingFlags.Instance).Any(m => m.Name == method),
        $"game patch target exists: {type.Name}.{method}");
