// Apple's AHAP files: JSON with "Pattern": [{"Event": ...}, {"Parameter": ...}, {"ParameterCurve": ...}]. Times are seconds.
#include "ghp_pattern.h"
#include <algorithm>
#include <cctype>
#include <cmath>
#include <cstdio>
#include <cstdlib>
#include <utility>

namespace ghp {
namespace {

struct Json {
    enum Kind { Null, Bool, Number, Text, List, Object } kind = Null;
    double number = 0;
    std::string text;
    std::vector<Json> list;                            // also the values of an object
    std::vector<std::string> keys;
    const Json* get(const char* key) const {
        for (std::size_t i = 0; i < keys.size(); ++i) if (keys[i] == key) return &list[i];
        return nullptr;
    }
    double num(const char* key, double none) const {
        const Json* j = get(key);
        return j && (j->kind == Number || j->kind == Bool) ? j->number : none;
    }
    std::string str(const char* key) const {
        const Json* j = get(key);
        return j && j->kind == Text ? j->text : "";
    }
};

class Reader {
public:
    explicit Reader(const std::string& s) : p(s.c_str()), end(s.c_str() + s.size()), begin(s.c_str()) {}
    bool read(Json& j) {
        if (end - p >= 3 && p[0] == '\xEF' && p[1] == '\xBB' && p[2] == '\xBF') p += 3;
        return value(j, 0) && (space(), p == end);
    }
    std::size_t line() const { return 1 + static_cast<std::size_t>(std::count(begin, p, '\n')); }

private:
    const char *p, *end, *begin;
    void space() { while (p < end && (*p == ' ' || *p == '\t' || *p == '\n' || *p == '\r')) ++p; }
    bool word(const char* w) {
        const char* q = p;
        for (; *w; ++w, ++q) if (q >= end || *q != *w) return false;
        p = q;
        return true;
    }
    bool text(std::string& s) {
        for (++p; p < end && *p != '"'; ++p) {
            if (static_cast<unsigned char>(*p) < 0x20) return false;
            if (*p != '\\') { s += *p; continue; }
            if (++p >= end) return false;
            switch (*p) {
            case 'n': s += '\n'; break;
            case 't': s += '\t'; break;
            case 'r': case 'b': case 'f': s += ' '; break;
            case 'u':                                  // only in names of files and authors: nothing here needs them
                for (int i = 0; i < 4; ++i) if (++p >= end || !std::isxdigit(static_cast<unsigned char>(*p))) return false;
                s += '?';
                break;
            case '"': case '\\': case '/': s += *p; break;
            default: return false;
            }
        }
        if (p >= end) return false;
        ++p;
        return true;
    }
    bool value(Json& j, int depth) {
        space();
        if (p >= end || depth > 32) return false;
        if (*p == '{' || *p == '[') {
            const bool object = *p == '{';
            const char close = object ? '}' : ']';
            j.kind = object ? Json::Object : Json::List;
            ++p; space();
            if (p < end && *p == close) { ++p; return true; }
            for (;;) {
                if (object) {
                    space();
                    std::string key;
                    if (p >= end || *p != '"' || !text(key)) return false;
                    space();
                    if (p >= end || *p++ != ':') return false;
                    j.keys.push_back(std::move(key));
                }
                j.list.emplace_back();
                if (!value(j.list.back(), depth + 1)) return false;
                space();
                if (p >= end) return false;
                if (*p == close) { ++p; return true; }
                if (*p++ != ',') return false;
            }
        }
        if (*p == '"') { j.kind = Json::Text; return text(j.text); }
        if (word("true")) { j.kind = Json::Bool; j.number = 1; return true; }
        if (word("false")) { j.kind = Json::Bool; return true; }
        if (word("null")) return true;
        if (*p != '-' && !(*p >= '0' && *p <= '9')) return false;
        // by hand: strtod reads the comma of some countries' numbers
        const bool minus = *p == '-';
        if (minus) ++p;
        double v = 0, scale = 1;
        int digits = 0, e = 0;
        for (; p < end && *p >= '0' && *p <= '9'; ++p, ++digits) v = v * 10 + (*p - '0');
        if (p < end && *p == '.') for (++p; p < end && *p >= '0' && *p <= '9'; ++p, ++digits) { scale /= 10; v += (*p - '0') * scale; }
        if (!digits) return false;
        if (p < end && (*p == 'e' || *p == 'E')) {
            ++p;
            const bool down = p < end && *p == '-';
            if (p < end && (*p == '-' || *p == '+')) ++p;
            if (p >= end || !(*p >= '0' && *p <= '9')) return false;
            for (; p < end && *p >= '0' && *p <= '9'; ++p) e = std::min(400, e * 10 + (*p - '0'));
            v *= std::pow(10.0, down ? -e : e);
        }
        j.kind = Json::Number;
        j.number = minus ? -v : v;
        return true;
    }
};

// Apple's fades have no unit ("higher values increase the time exponentially"). Our estimate: 10 ms to 1 s
double fade_ms(double v) { return v <= 0 ? 0 : 10 * std::pow(100.0, unit(v)); }
double fade_value(double ms) { return ms <= 10 ? (ms > 0 ? 0.01 : 0) : unit(std::log(ms / 10) / std::log(100.0)); }

// Curves and single changes of one control, in the order of the file: from each start on, the newest one counts
struct Piece { double time; std::vector<Point> points; };
std::vector<Point> join(std::vector<Piece>& pieces, double none) {
    std::stable_sort(pieces.begin(), pieces.end(), [](const Piece& a, const Piece& b) { return a.time < b.time; });
    std::vector<Point> out;
    for (const Piece& p : pieces) {
        const double before = curve_at(out, p.time, none);
        while (!out.empty() && out.back().time >= p.time) out.pop_back();
        if (p.time > 0 && !p.points.empty() && p.points.front().value != before) out.push_back({p.time, before}); // a step
        out.insert(out.end(), p.points.begin(), p.points.end());
    }
    return out;
}

std::string n(double v) {
    char b[32];
    std::snprintf(b, sizeof b, "%.6f", v);
    std::string s = b;
    for (char& c : s) if (c == ',') c = '.';
    while (s.back() == '0') s.pop_back();
    if (s.back() == '.') s.pop_back();
    return s == "-0" ? "0" : s;
}
std::string parameter(const char* id, double v) { return std::string("{\"ParameterID\": \"") + id + "\", \"ParameterValue\": " + n(v) + "}"; }

} // namespace

Result from_ahap(const std::string& text, Pattern& out) {
    if (text.size() > 8u << 20) return {InvalidArgument, "the AHAP text is larger than 8 MB"};
    Json root;
    Reader r(text);
    if (!r.read(root)) return {InvalidArgument, "not JSON: mistake in line " + std::to_string(r.line())};
    const Json* list = root.get("Pattern");
    if (!list || list->kind != Json::List) return {InvalidArgument, "no \"Pattern\" list: not an AHAP file"};

    Pattern p;
    std::vector<Piece> strong, sharp;
    const auto ms = [](double s) { return std::min(kLongest, std::max(0.0, s * 1000)); }; // as Apple does: put into range
    const auto control = [&](const std::string& id, Piece&& piece) {
        const bool i = id == "HapticIntensityControl", s = id == "HapticSharpnessControl";
        if (!i && !s) { ++p.skipped; return; }
        for (Point& q : piece.points) q.value = std::min(1.0, std::max(i ? 0.0 : -1.0, q.value));
        (i ? strong : sharp).push_back(std::move(piece));
    };
    std::size_t points = 0;
    for (const Json& item : list->list) {
        if (const Json* e = item.get("Event")) {
            const std::string type = e->str("EventType");
            const bool tap = type == "HapticTransient", buzz = type == "HapticContinuous";
            if (!tap && !buzz) { ++p.skipped; continue; } // sounds
            Buzz b;
            b.time = ms(e->num("Time", 0));
            if (const Json* a = e->get("EventParameters")) for (const Json& q : a->list) {
                const std::string id = q.str("ParameterID");
                const double v = q.num("ParameterValue", 0);
                if (id == "HapticIntensity") b.intensity = unit(v);
                else if (id == "HapticSharpness") b.sharpness = unit(v);
                else if (id == "AttackTime") b.attack = unit(v);
                else if (id == "DecayTime") b.decay = unit(v);
                else if (id == "ReleaseTime") b.release = unit(v);
                else if (id == "Sustained") b.sustained = v >= 0.5;
                else ++p.skipped;
            }
            if (tap) {
                p.taps.push_back({b.time, b.intensity, b.sharpness});
            } else {
                b.length = ms(e->num("EventDuration", 0));
                if (b.length <= 0) b.length = 30000; // "no fixed end": as long as Apple's longest
                b.length = std::min(b.length, kLongest - b.time);
                if (b.length <= 0) { ++p.skipped; continue; }
                b.shaped = b.attack > 0 || b.release > 0 || !b.sustained;
                b.fade_in = std::min(fade_ms(b.attack), b.length);
                b.fade_out = std::min(fade_ms(b.release), b.length - b.fade_in);
                b.decay_ms = b.sustained ? 0 : std::max(10.0, fade_ms(b.decay));
                p.buzzes.push_back(b);
            }
            if (p.taps.size() + p.buzzes.size() > kMostEvents) return {InvalidArgument, "a pattern holds 8192 events at most"};
        } else if (const Json* q = item.get("Parameter")) {
            const double t = ms(q->num("Time", 0));
            control(q->str("ParameterID"), {t, {{t, q->num("ParameterValue", 0)}}});
        } else if (const Json* c = item.get("ParameterCurve")) {
            Piece piece{ms(c->num("Time", 0)), {}};
            if (const Json* a = c->get("ParameterCurveControlPoints"))
                for (const Json& w : a->list) piece.points.push_back({ms(piece.time / 1000 + w.num("Time", 0)), w.num("ParameterValue", 0)});
            std::stable_sort(piece.points.begin(), piece.points.end(), [](const Point& a, const Point& b) { return a.time < b.time; });
            points += piece.points.size();
            if (points > kMostPoints) return {InvalidArgument, "a curve holds 16384 points at most"};
            control(c->str("ParameterID"), std::move(piece));
        } else {
            ++p.skipped;
        }
    }
    p.intensity = join(strong, 1);
    p.sharpness = join(sharp, 0);
    p.sort();
    out = std::move(p);
    return {};
}

std::string to_ahap(const Pattern& p) {
    std::string s = "{\n  \"Version\": 1.0,\n  \"Pattern\": [";
    bool first = true;
    const auto item = [&](const std::string& t) { s += (first ? "\n    " : ",\n    ") + t; first = false; };
    for (const Tap& t : p.taps)
        item("{\"Event\": {\"Time\": " + n(t.time / 1000) + ", \"EventType\": \"HapticTransient\", \"EventParameters\": [" + parameter("HapticIntensity", t.intensity) + ", " +
             parameter("HapticSharpness", t.sharpness) + "]}}");
    for (const Buzz& b : p.buzzes) {
        std::string e = "{\"Event\": {\"Time\": " + n(b.time / 1000) + ", \"EventType\": \"HapticContinuous\", \"EventDuration\": " + n(b.length / 1000) + ", \"EventParameters\": [" +
                        parameter("HapticIntensity", b.intensity) + ", " + parameter("HapticSharpness", b.sharpness);
        const double in = b.shaped ? b.attack : fade_value(b.fade_in), out = b.shaped ? b.release : fade_value(b.fade_out);
        if (in > 0) e += ", " + parameter("AttackTime", in);
        if (out > 0) e += ", " + parameter("ReleaseTime", out);
        if (!b.sustained) e += ", " + parameter("DecayTime", b.decay) + ", " + parameter("Sustained", 0);
        item(e + "]}}");
    }
    const auto curve = [&](const char* id, const std::vector<Point>& c) {
        // 16 points in each: what Apple's own examples stay below
        for (std::size_t i = 0; i < c.size(); i += 15) {
            std::string e = std::string("{\"ParameterCurve\": {\"ParameterID\": \"") + id + "\", \"Time\": " + n(c[i].time / 1000) + ", \"ParameterCurveControlPoints\": [";
            const std::size_t last = std::min(c.size(), i + 16);
            for (std::size_t k = i; k < last; ++k)
                e += (k > i ? ", " : "") + ("{\"Time\": " + n((c[k].time - c[i].time) / 1000) + ", \"ParameterValue\": " + n(c[k].value) + "}");
            item(e + "]}}");
            if (last == c.size()) break;
        }
    };
    curve("HapticIntensityControl", p.intensity);
    curve("HapticSharpnessControl", p.sharpness);
    return s + "\n  ]\n}\n";
}

} // namespace ghp
