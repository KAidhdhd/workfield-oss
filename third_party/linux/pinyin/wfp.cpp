// SPDX-License-Identifier: LGPL-2.1-or-later
// Pinyin engine behind the app's own candidate bar. C ABI + JNI. One engine per process, used from one worker thread.
// Links libime (LGPL-2.1+) unmodified; ship as a separate shared library so it stays replaceable.
#include <libime/core/historybigram.h>
#include <libime/core/userlanguagemodel.h>
#include <libime/pinyin/pinyincontext.h>
#include <libime/pinyin/pinyindecoder.h>
#include <libime/pinyin/pinyindictionary.h>
#include <libime/pinyin/pinyinime.h>
#include <algorithm>
#include <cstdio>
#include <fstream>
#include <memory>
#include <mutex>
#include <string>
#include <unordered_set>
#include <vector>
using namespace libime;
namespace {
struct Engine {
    std::unique_ptr<PinyinIME> ime;
    std::unique_ptr<PinyinContext> ctx;
    std::string raw, home;           // what the context holds now
    std::vector<int> picks;
    std::mutex lock;
};
bool letters(const std::string &s) { return !s.empty() && s.size() <= 64 && std::all_of(s.begin(), s.end(), [](char c) { return (c >= 'a' && c <= 'z') || c == '\''; }); }
template <class F> bool save(const std::string &path, F &&f) {
    const std::string tmp = path + ".new";
    { std::ofstream o(tmp, std::ios::binary | std::ios::trunc); if (!o) return false; f(o); o.flush(); if (!o) return false; }
    return std::rename(tmp.c_str(), path.c_str()) == 0;
}
} // namespace
extern "C" {
Engine *wfp_open(const char *dict, const char *model, const char *home) try {
    auto e = std::make_unique<Engine>(); e->home = home ? home : "";
    auto d = std::make_unique<PinyinDictionary>(); d->load(PinyinDictionary::SystemDict, dict, PinyinDictFormat::Binary);
    e->ime = std::make_unique<PinyinIME>(std::move(d), std::make_unique<UserLanguageModel>(model));
    e->ime->setNBest(2); e->ime->setScoreFilter(1.0f); e->ime->setFuzzyFlags({PinyinFuzzyFlag::CommonTypo, PinyinFuzzyFlag::Inner});
    if (!e->home.empty()) {
        // Learned words are a convenience. A damaged file must never stop typing.
        try { std::ifstream i(e->home + "/user.dict", std::ios::binary); if (i) e->ime->dict()->load(PinyinDictionary::UserDict, i, PinyinDictFormat::Binary); } catch (...) {}
        try { std::ifstream i(e->home + "/user.history", std::ios::binary); if (i) e->ime->model()->load(i); } catch (...) {}
    }
    e->ctx = std::make_unique<PinyinContext>(e->ime.get());
    return e.release();
} catch (...) { return nullptr; }
// The app keeps the whole composition: the letters, and which row was picked at each step. The engine only replays it,
// so a lost or late answer can never leave the two out of step.
static std::vector<size_t> rows(Engine *e, int limit) {
    std::vector<size_t> r; std::unordered_set<std::string> seen; const auto &list = e->ctx->candidatesToCursor();
    for (size_t i = 0; i < list.size() && int(r.size()) < limit; ++i) {
        auto t = list[i].toString(); if (!t.empty() && !list[i].sentence().empty() && seen.insert(t).second) r.push_back(i);
    }
    return r;
}
static constexpr int kRows = 90;
static bool settle(Engine *e, const std::string &raw, const std::vector<int> &picks) {
    const bool more = !e->raw.empty() && e->picks == picks && raw.size() > e->raw.size() && raw.compare(0, e->raw.size(), e->raw) == 0 && e->ctx->cursor() == e->ctx->size();
    if (more) e->ctx->type(std::string_view(raw).substr(e->raw.size()));
    else if (e->raw != raw || e->picks != picks) {
        e->raw.clear(); e->ctx->clear(); e->ctx->type(raw);
        for (int p : picks) { auto r = rows(e, kRows); if (e->ctx->selected() || p < 0 || p >= int(r.size())) { e->ctx->clear(); return false; } e->ctx->selectCandidatesToCursor(r[p]); }
    }
    e->raw = raw; e->picks = picks; return true;
}
static void forget(Engine *e) { try { e->ctx->clear(); } catch (...) {} e->raw.clear(); e->picks.clear(); }
// Answer: "<letters settled>\t<text settled>\n" then "<letters used>\t<text>\n" per row. Returns the length needed; nothing is written past cap.
int wfp_query(Engine *e, const char *raw, const int *picks, int np, int limit, char *out, int cap) try {
    std::lock_guard g(e->lock); const std::string s = raw; const std::vector<int> v(picks, picks + np);
    if (!letters(s) || !settle(e, s, v)) { forget(e); return 0; }
    std::string r = std::to_string(e->ctx->selectedLength()) + "\t" + e->ctx->selectedSentence() + "\n";
    if (!e->ctx->selected()) { const auto &list = e->ctx->candidatesToCursor(); for (size_t i : rows(e, std::min(limit, kRows))) r += std::to_string(list[i].sentence().back()->to()->index()) + "\t" + list[i].toString() + "\n"; }
    if (int(r.size()) <= cap) std::copy(r.begin(), r.end(), out);
    return int(r.size());
} catch (...) { forget(e); return -1; }
// Call only for text that really went to a page that may be remembered.
int wfp_learn(Engine *e, const char *raw, const int *picks, int np) try {
    std::lock_guard g(e->lock); const bool ok = letters(raw) && settle(e, raw, std::vector<int>(picks, picks + np)) && e->ctx->selected();
    if (ok) e->ctx->learn(); forget(e); return ok;
} catch (...) { forget(e); return -1; }
int wfp_save(Engine *e) try {
    std::lock_guard g(e->lock); if (e->home.empty()) return 0;
    return save(e->home + "/user.dict", [&](std::ostream &o) { e->ime->dict()->save(PinyinDictionary::UserDict, o, PinyinDictFormat::Binary); }) &&
           save(e->home + "/user.history", [&](std::ostream &o) { e->ime->model()->save(o); });
} catch (...) { return -1; }
void wfp_close(Engine *e) { delete e; }
}
#ifdef __ANDROID__
#include <jni.h>
static std::string str(JNIEnv *v, jbyteArray a) { std::string s(size_t(v->GetArrayLength(a)), 0); v->GetByteArrayRegion(a, 0, jsize(s.size()), reinterpret_cast<jbyte *>(s.data())); return s; }
#define JF(r, n) extern "C" JNIEXPORT r JNICALL Java_com_kai_focuspod_suite_linux_market_PinyinEngine_##n
JF(jlong, open)(JNIEnv *v, jclass, jbyteArray d, jbyteArray m, jbyteArray h) { return reinterpret_cast<jlong>(wfp_open(str(v, d).c_str(), str(v, m).c_str(), str(v, h).c_str())); }
static std::vector<int> ints(JNIEnv *v, jintArray a) { std::vector<int> r(size_t(v->GetArrayLength(a))); v->GetIntArrayRegion(a, 0, jsize(r.size()), r.data()); return r; }
JF(jbyteArray, query)(JNIEnv *v, jclass, jlong p, jbyteArray r, jintArray c, jint n) {
    std::vector<char> b(32768); auto k = ints(v, c); int len = wfp_query(reinterpret_cast<Engine *>(p), str(v, r).c_str(), k.data(), int(k.size()), n, b.data(), int(b.size()));
    if (len < 0 || len > int(b.size())) return nullptr; auto o = v->NewByteArray(len); if (o) v->SetByteArrayRegion(o, 0, len, reinterpret_cast<jbyte *>(b.data())); return o; }
JF(jint, learn)(JNIEnv *v, jclass, jlong p, jbyteArray r, jintArray c) { auto k = ints(v, c); return wfp_learn(reinterpret_cast<Engine *>(p), str(v, r).c_str(), k.data(), int(k.size())); }
JF(jint, save)(JNIEnv *, jclass, jlong p) { return wfp_save(reinterpret_cast<Engine *>(p)); }
JF(void, close)(JNIEnv *, jclass, jlong p) { wfp_close(reinterpret_cast<Engine *>(p)); }
#endif
