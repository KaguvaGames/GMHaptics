// Android: VibrationEffect, by AndroidSource/Java/GMHapticsPhone.java
#include "../core/ghp_engine.h"
#include <jni.h>

namespace ghp {
namespace {

JavaVM* g_vm = nullptr;
jclass g_class = nullptr;
std::mutex g_lock;
Caps g_caps;

JNIEnv* env() {
    if (!g_vm) return nullptr;
    JNIEnv* e = nullptr;
    if (g_vm->GetEnv(reinterpret_cast<void**>(&e), JNI_VERSION_1_6) == JNI_OK) return e;
    struct Detach { bool on = false; ~Detach() { if (on) g_vm->DetachCurrentThread(); } };
    thread_local Detach d;
    if (g_vm->AttachCurrentThread(&e, nullptr) != JNI_OK) return nullptr;
    d.on = true;
    return e;
}
// What Java answers: null = done, or "-6 words"
Result answer(JNIEnv* e, jobject o) {
    if (e->ExceptionCheck()) {
        e->ExceptionDescribe();
        e->ExceptionClear();
        return {Failed, "Java error, see logcat"};
    }
    if (!o) return {};
    const auto s = static_cast<jstring>(o);
    const char* c = e->GetStringUTFChars(s, nullptr);
    const std::string t = c ? c : "";
    if (c) e->ReleaseStringUTFChars(s, c);
    e->DeleteLocalRef(s);
    if (t.size() < 4 || t[0] != '-') return {Failed, t};
    return {'0' - t[1], t.substr(3)};
}

struct Phone : Device {
    Caps caps() override {
        std::lock_guard<std::mutex> g(g_lock);
        return g_caps;
    }
    Result run(const Order& o) override {
        JNIEnv* e = env();
        if (!e || !g_class) return {NotSupported, "the game has not started yet"};
        static const jmethodID m = e->GetStaticMethodID(g_class, "run", "(I[I[F[FFZ)Ljava/lang/String;");
        const auto n = static_cast<jsize>(o.steps.size());
        std::vector<jint> ms;
        std::vector<jfloat> a, s;
        for (const Order::Step& x : o.steps) {
            ms.push_back(static_cast<jint>(x.ms));
            a.push_back(static_cast<jfloat>(x.a));
            s.push_back(static_cast<jfloat>(x.s));
        }
        jintArray jms = e->NewIntArray(n);
        jfloatArray ja = e->NewFloatArray(n), js = e->NewFloatArray(n);
        if (!m || !jms || !ja || !js) { e->ExceptionClear(); return {Failed, "Java has no memory"}; }
        e->SetIntArrayRegion(jms, 0, n, ms.data());
        e->SetFloatArrayRegion(ja, 0, n, a.data());
        e->SetFloatArrayRegion(js, 0, n, s.data());
        const Result r = answer(e, e->CallStaticObjectMethod(g_class, m, static_cast<jint>(o.kind), jms, ja, js, static_cast<jfloat>(o.sharpness), static_cast<jboolean>(o.repeat)));
        e->DeleteLocalRef(jms);
        e->DeleteLocalRef(ja);
        e->DeleteLocalRef(js);
        return r;
    }
    Result feedback(int kind, double strength) override {
        JNIEnv* e = env();
        if (!e || !g_class) return {NotSupported, ""};
        if (strength <= 0) return {};
        static const jmethodID m = e->GetStaticMethodID(g_class, "feedback", "(I)Ljava/lang/String;");
        return answer(e, e->CallStaticObjectMethod(g_class, m, static_cast<jint>(kind)));
    }
    void usage(int u) override {
        JNIEnv* e = env();
        if (!e || !g_class) return;
        static const jmethodID m = e->GetStaticMethodID(g_class, "usage", "(I)V");
        e->CallStaticVoidMethod(g_class, m, static_cast<jint>(u));
        if (e->ExceptionCheck()) e->ExceptionClear();
    }
};

} // namespace
std::shared_ptr<Device> make_device() { return std::make_shared<Phone>(); }
} // namespace ghp

#define GHP_JNI(name) extern "C" JNIEXPORT void JNICALL Java_com_gamemaker_GMHaptics_GMHapticsPhone_##name
// primitives: how long click, tick, low tick and thud are, 0 = not there. points: of an envelope, 0 = none
GHP_JNI(nativeInit)(JNIEnv* e, jclass c, jboolean found, jboolean amplitude, jintArray primitives, jint points, jint shortest, jint longest, jfloat resonance) {
    if (!ghp::g_class) {
        e->GetJavaVM(&ghp::g_vm);
        ghp::g_class = static_cast<jclass>(e->NewGlobalRef(c));
    }
    jint p[ghp::kPrimitives] = {};
    e->GetIntArrayRegion(primitives, 0, ghp::kPrimitives, p);
    std::lock_guard<std::mutex> g(ghp::g_lock);
    ghp::Caps& k = ghp::g_caps;
    k.level = !found ? ghp::None : points > 0 ? ghp::Full : amplitude ? ghp::Strength : ghp::OnOff;
    for (int i = 0; i < ghp::kPrimitives; ++i) k.primitive_ms[i] = p[i];
    k.points = points;
    if (points > 0) { k.point_min = shortest; k.point_max = longest; }
    k.resonance = resonance > 0 ? static_cast<double>(resonance) : 0;
    k.backend = found ? "Android VibrationEffect" : "none";
}
GHP_JNI(nativeTouch)(JNIEnv*, jclass, jint setting) {
    std::lock_guard<std::mutex> g(ghp::g_lock);
    ghp::g_caps.touch_setting = setting;
}
GHP_JNI(nativeLeft)(JNIEnv*, jclass) { ghp::Engine::get().app_left(); }
GHP_JNI(nativeBack)(JNIEnv*, jclass) { ghp::Engine::get().app_back(); }
