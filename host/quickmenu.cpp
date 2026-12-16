#include "quickmenu.hpp"

#include <algorithm>
#include <cstring>
#include <fstream>
#include <cmath>
#define STB_TRUETYPE_IMPLEMENTATION
#include "../third_party/stb/stb_truetype.h"

namespace quickmenu {
namespace {

// The font: 5 x 8 pixels per letter, printable ASCII (32 to 126), drawn for this project (no font file, no licence to carry). One letter a
// line, its 8 rows from the top separated by spaces, '#' a lit pixel. Capitals and digits use rows 0 to 6; row 7 is for the tails of
// g, j, p, q, y and the comma.
constexpr const char *kFont[95] = {
    "..... ..... ..... ..... ..... ..... ..... .....",  // space
    "..#.. ..#.. ..#.. ..#.. ..#.. ..... ..#.. .....",  // !
    ".#.#. .#.#. ..... ..... ..... ..... ..... .....",  // "
    ".#.#. .#.#. ##### .#.#. ##### .#.#. .#.#. .....",  // #
    "..#.. .#### #.#.. .###. ..#.# ####. ..#.. .....",  // $
    "##... ##..# ...#. ..#.. .#... #..## ...## .....",  // %
    ".##.. #..#. #.#.. .#... #.#.# #..#. .##.# .....",  // &
    "..#.. ..#.. ..... ..... ..... ..... ..... .....",  // '
    "...#. ..#.. .#... .#... .#... ..#.. ...#. .....",  // (
    ".#... ..#.. ...#. ...#. ...#. ..#.. .#... .....",  // )
    "..... ..#.. #.#.# .###. #.#.# ..#.. ..... .....",  // *
    "..... ..#.. ..#.. ##### ..#.. ..#.. ..... .....",  // +
    "..... ..... ..... ..... ..... .##.. ..#.. .#...",  // ,
    "..... ..... ..... ##### ..... ..... ..... .....",  // -
    "..... ..... ..... ..... ..... .##.. .##.. .....",  // .
    "..... ....# ...#. ..#.. .#... #.... ..... .....",  // /
    ".###. #...# #..## #.#.# ##..# #...# .###. .....",  // 0
    "..#.. .##.. ..#.. ..#.. ..#.. ..#.. .###. .....",  // 1
    ".###. #...# ....# ...#. ..#.. .#... ##### .....",  // 2
    "##### ...#. ..#.. ...#. ....# #...# .###. .....",  // 3
    "...#. ..##. .#.#. #..#. ##### ...#. ...#. .....",  // 4
    "##### #.... ####. ....# ....# #...# .###. .....",  // 5
    "..##. .#... #.... ####. #...# #...# .###. .....",  // 6
    "##### ....# ...#. ..#.. .#... .#... .#... .....",  // 7
    ".###. #...# #...# .###. #...# #...# .###. .....",  // 8
    ".###. #...# #...# .#### ....# ...#. .##.. .....",  // 9
    "..... .##.. .##.. ..... .##.. .##.. ..... .....",  // :
    "..... .##.. .##.. ..... .##.. ..#.. .#... .....",  // ;
    "...#. ..#.. .#... #.... .#... ..#.. ...#. .....",  // <
    "..... ..... ##### ..... ##### ..... ..... .....",  // =
    ".#... ..#.. ...#. ....# ...#. ..#.. .#... .....",  // >
    ".###. #...# ....# ...#. ..#.. ..... ..#.. .....",  // ?
    ".###. #...# ....# .##.# #.#.# #.#.# .###. .....",  // @
    ".###. #...# #...# ##### #...# #...# #...# .....",  // A
    "####. #...# #...# ####. #...# #...# ####. .....",  // B
    ".###. #...# #.... #.... #.... #...# .###. .....",  // C
    "####. #...# #...# #...# #...# #...# ####. .....",  // D
    "##### #.... #.... ####. #.... #.... ##### .....",  // E
    "##### #.... #.... ####. #.... #.... #.... .....",  // F
    ".###. #...# #.... #.### #...# #...# .#### .....",  // G
    "#...# #...# #...# ##### #...# #...# #...# .....",  // H
    ".###. ..#.. ..#.. ..#.. ..#.. ..#.. .###. .....",  // I
    "..### ...#. ...#. ...#. ...#. #..#. .##.. .....",  // J
    "#...# #..#. #.#.. ##... #.#.. #..#. #...# .....",  // K
    "#.... #.... #.... #.... #.... #.... ##### .....",  // L
    "#...# ##.## #.#.# #.#.# #...# #...# #...# .....",  // M
    "#...# #...# ##..# #.#.# #..## #...# #...# .....",  // N
    ".###. #...# #...# #...# #...# #...# .###. .....",  // O
    "####. #...# #...# ####. #.... #.... #.... .....",  // P
    ".###. #...# #...# #...# #.#.# #..#. .##.# .....",  // Q
    "####. #...# #...# ####. #.#.. #..#. #...# .....",  // R
    ".#### #.... #.... .###. ....# ....# ####. .....",  // S
    "##### ..#.. ..#.. ..#.. ..#.. ..#.. ..#.. .....",  // T
    "#...# #...# #...# #...# #...# #...# .###. .....",  // U
    "#...# #...# #...# #...# #...# .#.#. ..#.. .....",  // V
    "#...# #...# #...# #.#.# #.#.# #.#.# .#.#. .....",  // W
    "#...# #...# .#.#. ..#.. .#.#. #...# #...# .....",  // X
    "#...# #...# .#.#. ..#.. ..#.. ..#.. ..#.. .....",  // Y
    "##### ....# ...#. ..#.. .#... #.... ##### .....",  // Z
    ".###. .#... .#... .#... .#... .#... .###. .....",  // [
    "..... #.... .#... ..#.. ...#. ....# ..... .....",  // backslash
    ".###. ...#. ...#. ...#. ...#. ...#. .###. .....",  // ]
    "..#.. .#.#. #...# ..... ..... ..... ..... .....",  // ^
    "..... ..... ..... ..... ..... ..... ##### .....",  // _
    ".#... ..#.. ..... ..... ..... ..... ..... .....",  // `
    "..... ..... .###. ....# .#### #...# .#### .....",  // a
    "#.... #.... #.##. ##..# #...# #...# ####. .....",  // b
    "..... ..... .###. #.... #.... #...# .###. .....",  // c
    "....# ....# .##.# #..## #...# #...# .#### .....",  // d
    "..... ..... .###. #...# ##### #.... .###. .....",  // e
    "..##. .#..# .#... ###.. .#... .#... .#... .....",  // f
    "..... ..... .#### #...# #...# .#### ....# .###.",  // g
    "#.... #.... #.##. ##..# #...# #...# #...# .....",  // h
    "..#.. ..... .##.. ..#.. ..#.. ..#.. .###. .....",  // i
    "...#. ..... ..##. ...#. ...#. ...#. #..#. .##..",  // j
    "#.... #.... #..#. #.#.. ##... #.#.. #..#. .....",  // k
    ".##.. ..#.. ..#.. ..#.. ..#.. ..#.. .###. .....",  // l
    "..... ..... ##.#. #.#.# #.#.# #.#.# #.#.# .....",  // m
    "..... ..... #.##. ##..# #...# #...# #...# .....",  // n
    "..... ..... .###. #...# #...# #...# .###. .....",  // o
    "..... ..... ####. #...# #...# ####. #.... #....",  // p
    "..... ..... .#### #...# #...# .#### ....# ....#",  // q
    "..... ..... #.##. ##..# #.... #.... #.... .....",  // r
    "..... ..... .###. #.... .###. ....# ####. .....",  // s
    ".#... .#... ###.. .#... .#... .#..# ..##. .....",  // t
    "..... ..... #...# #...# #...# #..## .##.# .....",  // u
    "..... ..... #...# #...# #...# .#.#. ..#.. .....",  // v
    "..... ..... #...# #...# #.#.# #.#.# .#.#. .....",  // w
    "..... ..... #...# .#.#. ..#.. .#.#. #...# .....",  // x
    "..... ..... #...# #...# #...# .#### ....# .###.",  // y
    "..... ..... ##### ...#. ..#.. .#... ##### .....",  // z
    "...#. ..#.. ..#.. .#... ..#.. ..#.. ...#. .....",  // {
    "..#.. ..#.. ..#.. ..#.. ..#.. ..#.. ..#.. .....",  // |
    ".#... ..#.. ..#.. ...#. ..#.. ..#.. .#... .....",  // }
    "..... ..... .#... #.#.# ...#. ..... ..... .....",  // ~
};

constexpr int kEntries = 13;
constexpr int kGroups[4][7] = {{0,10,-1},{7,4,3,5,6,11,12},{8,9,-1},{1,2,-1}};
constexpr int kCounts[] = {2,7,2,2};
constexpr const char *kCategories[] = {"Game", "Graphics", "Controls", "Save States"};
constexpr Command kCommands[kEntries] = {Command::resume,Command::save,Command::load,Command::look,Command::scale,Command::sharp_2d,Command::overscan,Command::fullscreen,Command::keys,Command::change_keys,Command::quit,Command::aspect,Command::hd};
constexpr const char *kKeys[kEntries] = {"F1","F5","F8","F2","","","","F11","","","","","F3"};
constexpr int kVisibleRows = 11;  // lines of the keys page shown at once; the page scrolls
constexpr int kKeysPageChars = 58;

constexpr std::uint32_t rgba(int r, int g, int b, int a) {
    return static_cast<std::uint32_t>(r) | static_cast<std::uint32_t>(g) << 8 | static_cast<std::uint32_t>(b) << 16 | static_cast<std::uint32_t>(a) << 24;
}
constexpr std::uint32_t kPanel = rgba(16, 21, 33, 248), kFrame = rgba(65, 83, 111, 255), kTitle = rgba(240, 200, 110, 255),
                        kText = rgba(226, 229, 236, 255), kBar = rgba(48, 65, 93, 255), kBarText = rgba(255, 220, 150, 255),
                        kDim = rgba(140, 146, 162, 255), kBarDim = rgba(245, 203, 119, 255);

// Font data stays alive for the lifetime of the stb font info.
struct MenuFont {
    std::vector<unsigned char> bytes;
    stbtt_fontinfo info{};
    bool ready = false;
    explicit MenuFont(const char *path) {
        std::ifstream f(path, std::ios::binary | std::ios::ate);
        if (!f) return;
        const auto size = f.tellg();
        if (size <= 0 || size > 16 * 1024 * 1024) return;
        bytes.resize(static_cast<std::size_t>(size));
        f.seekg(0);
        if (!f.read(reinterpret_cast<char *>(bytes.data()), static_cast<std::streamsize>(bytes.size()))) return;
        const int offset = stbtt_GetFontOffsetForIndex(bytes.data(), 0);
        ready = offset >= 0 && stbtt_InitFont(&info, bytes.data(), offset);
    }
};

struct Canvas {
    Picture &p;
    void fill(int x, int y, int w, int h, std::uint32_t color) {
        const int x0 = std::max(0, x), y0 = std::max(0, y), x1 = std::min(p.width, x + w), y1 = std::min(p.height, y + h);
        for (int j = y0; j < y1; ++j) std::fill(p.rgba.begin() + j * p.width + x0, p.rgba.begin() + j * p.width + x1, color);
    }
    // one letter is 5 x 8 pixels of the font, each `s` x `s` screen pixels; a letter is 6 font pixels wide with its gap
    void text(int x, int y, int s, const std::string &line, std::uint32_t color) {
        static MenuFont medium("fonts/Rajdhani-Medium.ttf");
        static MenuFont semibold("fonts/Rajdhani-SemiBold.ttf");
        static MenuFont bold("fonts/Rajdhani-Bold.ttf");
        MenuFont &font = line == "NAMCO x CAPCOM" ? bold : (color == kBarText ? semibold : medium);
        if (font.ready) {
            // Keep the existing layout and mouse hit boxes intact.
            const float scale = stbtt_ScaleForPixelHeight(&font.info, 12.0f * s);
            int ascent, descent, gap;
            stbtt_GetFontVMetrics(&font.info, &ascent, &descent, &gap);
            const int baseline = y + static_cast<int>(std::round(ascent * scale)) - s;
            float pen = static_cast<float>(x);
            for (unsigned char ch : line) {
                const int cp = ch >= 32 && ch <= 126 ? ch : '?';
                int w, h, ox, oy, advance, bearing;
                unsigned char *bitmap = stbtt_GetCodepointBitmap(&font.info, scale, scale, cp, &w, &h, &ox, &oy);
                if (bitmap) {
                    for (int j = 0; j < h; ++j) for (int i = 0; i < w; ++i) {
                        const int px = static_cast<int>(std::round(pen)) + ox + i, py = baseline + oy + j;
                        if (px < 0 || py < 0 || px >= p.width || py >= p.height) continue;
                        const unsigned a = bitmap[j * w + i];
                        if (!a) continue;
                        auto &dst = p.rgba[py * p.width + px];
                        const unsigned da = dst >> 24, oa = a + (da * (255 - a) + 127) / 255;
                        std::uint32_t result = oa << 24;
                        for (int shift = 0; shift < 24; shift += 8) {
                            const unsigned fg = (color >> shift) & 255, bg = (dst >> shift) & 255;
                            result |= ((fg * a * 255 + bg * da * (255 - a) + oa * 127) / (oa * 255)) << shift;
                        }
                        dst = result;
                    }
                    stbtt_FreeBitmap(bitmap, nullptr);
                }
                stbtt_GetCodepointHMetrics(&font.info, cp, &advance, &bearing);
                pen += advance * scale;
            }
            return;
        }
        for (unsigned char c : line) {
            const char *glyph = kFont[(c >= 32 && c <= 126 ? c : '?') - 32];
            for (int row = 0; row < 8; ++row)
                for (int col = 0; col < 5; ++col)
                    if (glyph[row * 6 + col] == '#') fill(x + col * s, y + row * s, s, s, color);
            x += 6 * s;
        }
    }
};

std::string entry_text(int i, const Values &v, bool quit_armed) {
    switch (kCommands[i]) {
    case Command::resume: return "Resume";
    case Command::save: return "Quick save";
    case Command::load: return "Quick load";
    case Command::look: return "Picture look:  < " + v.look + " >";
    case Command::scale: {
        const char *label = v.scale_next == 1 ? "1x (480p)" : v.scale_next == 2 ? "2x (720p)" : v.scale_next == 3 ? "3x (1080p)" : "4x (4K)";
        return std::string("Resolution:  < ") + label + " >";
    }
    case Command::sharp_2d: {
        static const char *const kNames[] = {"soft", "sharp", "sharpest"};
        const auto name = [](int n) { return kNames[n >= 0 && n <= 2 ? n : 1]; };
        if (v.sharp_locked) return std::string("Text and menus: ") + name(v.sharp_now) + " (set by PS2_SHARP_2D)";
        return std::string("Text and menus:  < ") + name(v.sharp_next) + " >" + (v.sharp_next != v.sharp_now ? "  at the next start" : "");
    }
    case Command::overscan: {
        static const char *const kCrop[] = {"off", "3%", "5%", "7%", "10%"};
        return std::string("Overscan crop:  < ") + kCrop[v.overscan >= 0 && v.overscan <= 4 ? v.overscan : 0] + " >";
    }
    case Command::aspect: return std::string("Aspect ratio:  < ") + (v.aspect_next ? "16:9" : "4:3") + " >" + (v.aspect_next != v.aspect_now ? "  (restart)" : "");
    case Command::hd: return v.hd_available ? std::string("HD Textures:  < ") + (v.hd ? "ON" : "OFF") + " >" : "HD Textures: unavailable";
    case Command::fullscreen: return std::string("Full screen: ") + (v.fullscreen ? "on" : "off");
    case Command::keys: return "Show keys";
    case Command::change_keys: return "Change keys";
    case Command::quit: return quit_armed ? "Really quit?  Enter / Cross again" : "Quit the game";
    default: return "";
    }
}

}  // namespace

int Menu::count() const { return page_ == Page::keys ? key_rows_ + 2 : kEntries; }

void Menu::fit() {
    const int shown = std::min(key_rows_, kVisibleRows);
    if (selected_ < key_rows_) {
        if (selected_ < top_) top_ = selected_;
        if (selected_ >= top_ + shown) top_ = selected_ - shown + 1;
    }
    top_ = std::clamp(top_, 0, std::max(0, key_rows_ - shown));
}

bool Menu::back() {
    if (page_ != Page::keys) { if (!category_focus_) { category_focus_ = true; quit_armed_ = false; return true; } return false; }
    page_ = Page::main;
    selected_ = main_selected_;
    capturing_ = false;
    defaults_armed_ = false;
    return true;
}

void Menu::open() {
    open_ = true;
    quit_armed_ = false;
    page_ = Page::main;
    capturing_ = false;
    defaults_armed_ = false;
    top_ = 0;
    selected_ = 0;
    category_ = 0;
    category_focus_ = true;
}

void Menu::move(int delta) {
    quit_armed_ = false;
    defaults_armed_ = false;
    const int n = count();
    if (page_ == Page::main) {
        if (category_focus_) { category_ = (category_ + delta + 4) % 4; selected_ = kGroups[category_][0]; }
        else { int pos = 0; while (pos < kCounts[category_] - 1 && kGroups[category_][pos] != selected_) ++pos;
            selected_ = kGroups[category_][(pos + delta + kCounts[category_]) % kCounts[category_]]; }
    } else selected_ = (selected_ + delta % n + n) % n;
    if (page_ == Page::keys) fit();
}

Command Menu::choose() {
    if (page_ == Page::keys) {
        if (selected_ < key_rows_) {
            capturing_ = true;
            return Command::key_edit;
        }
        if (selected_ == key_rows_) {
            if (!defaults_armed_) {
                defaults_armed_ = true;  // asks once
                return Command::none;
            }
            defaults_armed_ = false;
            return Command::key_defaults;
        }
        back();
        return Command::none;
    }
    if (category_focus_) { category_focus_ = false; return Command::none; }
    const Command c = kCommands[selected_];
    if (c == Command::change_keys) {
        main_selected_ = selected_;
        page_ = Page::keys;
        selected_ = 0;
        top_ = 0;
        capturing_ = false;
        defaults_armed_ = false;
        return c;
    }
    if (c != Command::quit) return c;
    if (quit_armed_) return c;
    quit_armed_ = true;  // asks once
    return Command::none;
}

Command Menu::side() const {
    if (page_ == Page::keys || category_focus_) return Command::none;
    const Command c = kCommands[selected_];
    return c == Command::look || c == Command::scale || c == Command::sharp_2d || c == Command::overscan || c == Command::fullscreen || c == Command::aspect || c == Command::hd ? c : Command::none;
}

bool Menu::select_at(int x, int y) {
    if (page_ == Page::keys) {
        if (capturing_ || entry_h_ <= 0 || x < entry_x_ || x >= entry_x_ + entry_w_) return false;
        int now = -1;
        if (y >= rows_y_ && y < rows_y_ + keys_shown_ * entry_h_) now = top_ + (y - rows_y_) / entry_h_;
        else if (y >= footer_y_ && y < footer_y_ + 2 * entry_h_) now = key_rows_ + (y - footer_y_) / entry_h_;
        if (now < 0) return false;
        if (now != selected_) defaults_armed_ = false;
        selected_ = now;
        return true;
    }
    if (entry_h_ <= 0 || x < entry_x_ || x >= entry_x_ + entry_w_ || y < entry_y_) return false;
    const int row = (y - entry_y_) / entry_h_;
    const int col = x - entry_x_;
    const int left_w = entry_w_ / 3;
    const int gap = entry_h_ / 2;
    int now = -1;
    if (col < left_w && row < 4) { category_ = row; category_focus_ = true; selected_ = kGroups[category_][0]; return true; }
    if (col >= left_w + gap && row < kCounts[category_]) { now = kGroups[category_][row]; category_focus_ = false; }
    if (now < 0) return false;
    if (now != selected_) quit_armed_ = false;
    selected_ = now;
    return true;
}

void Menu::draw_keys(int window_width, int window_height, const Values &values, Picture &out) {
    static const std::string kTitleText = "Change keys - the game waits", kHint = "Enter / click: change a key     Esc / Circle: back",
                             kFixed = "Not usable: F1 F2 F5 F8 F9 F11 (the program's)", kCapture = "Press a key or mouse button... (Esc: cancel)";
    key_rows_ = static_cast<int>(values.key_rows.size());
    fit();
    const int n = key_rows_, shown = std::min(n, kVisibleRows);
    keys_shown_ = shown;
    const int pad = 8, bar_h = 12, bar_pad = 5, label_chars = 18, keys_chars = 30;
    const int units_w = 2 * pad + 2 * bar_pad + kKeysPageChars * 6;
    const int units_h = pad + 8 + 12 + shown * bar_h + 3 + 2 * bar_h + 11 + 12 + 12 + 8 + pad;
    const int s = std::clamp(std::min(window_height * 4 / 5 / units_h, window_width * 23 / 25 / units_w), 1, 6);
    out.width = units_w * s;
    out.height = units_h * s;
    out.x = std::max(0, (window_width - out.width) / 2);
    out.y = std::max(0, (window_height - out.height) / 2);
    out.rgba.assign(static_cast<std::size_t>(out.width) * out.height, kPanel);
    Canvas c{out};
    const int frame = std::max(1, s / 2);
    c.fill(0, 0, out.width, frame, kFrame);
    c.fill(0, out.height - frame, out.width, frame, kFrame);
    c.fill(0, 0, frame, out.height, kFrame);
    c.fill(out.width - frame, 0, frame, out.height, kFrame);
    const auto fit_text = [](const std::string &t, std::size_t max) { return t.size() <= max ? t : t.substr(0, max - 3) + "..."; };
    const int text_x = (pad + bar_pad) * s, inner_w = out.width - 2 * pad * s;
    int y = pad * s;
    c.text(text_x, y, s, kTitleText, kTitle);
    if (n > shown) {
        const std::string where = std::to_string(top_ + 1) + "-" + std::to_string(top_ + shown) + " of " + std::to_string(n);
        c.text(out.width - text_x - static_cast<int>(where.size()) * 6 * s + s, y, s, where, kDim);
    }
    y += 8 * s + 6 * s;
    c.fill(pad * s, y, inner_w, std::max(1, s / 2), kFrame);
    y += 6 * s;
    entry_x_ = out.x + pad * s;
    entry_w_ = inner_w;
    entry_h_ = bar_h * s;
    rows_y_ = out.y + y;
    const auto line = [&](int index, const std::string &left, const std::string &right) {
        const bool lit = index == selected_;
        if (lit) c.fill(pad * s, y, inner_w, bar_h * s, kBar);
        const std::uint32_t color = lit ? kBarText : kText;
        c.text(text_x, y + 2 * s, s, left, color);
        if (!right.empty()) c.text(text_x + (label_chars + 1) * 6 * s, y + 2 * s, s, fit_text(right, keys_chars), color);
        y += bar_h * s;
    };
    for (int r = 0; r < shown; ++r) {
        const int index = top_ + r;
        const Values::KeyRow &row = values.key_rows[index];
        if (index == selected_ && capturing_) line(index, kCapture, "");
        else line(index, row.label, row.keys);
    }
    y += 3 * s;
    footer_y_ = out.y + y;
    line(n, defaults_armed_ ? "Really put back the default keys?  Enter / Cross again" : "Put back the default keys", "");
    line(n + 1, "Back", "");
    y += 5 * s;
    c.fill(pad * s, y, inner_w, std::max(1, s / 2), kFrame);
    y += 6 * s;
    c.text(text_x, y, s, fit_text(values.key_note, kKeysPageChars), kTitle);
    y += 12 * s;
    c.text(text_x, y, s, kHint, kDim);
    y += 12 * s;
    c.text(text_x, y, s, kFixed, kDim);
}

void Menu::draw(int window_width, int window_height, const Values &values, Picture &out) {
    if (page_ == Page::keys) {
        draw_keys(window_width, window_height, values, out);
        return;
    }
    const int pad = 8, bar_h = 18, bar_pad = 5;
    const int units_w = 450, units_h = 204;
    const int s = std::clamp(std::min(window_height * 9 / 10 / units_h, window_width * 23 / 25 / units_w), 1, 6);
    out.width = units_w * s;
    out.height = units_h * s;
    out.x = std::max(0, (window_width - out.width) / 2);
    out.y = std::max(0, (window_height - out.height) / 2);
    out.rgba.assign(static_cast<std::size_t>(out.width) * out.height, kPanel);
    Canvas c{out};
    const int frame = std::max(1, s / 2);
    c.fill(0, 0, out.width, frame, kFrame);
    c.fill(0, out.height - frame, out.width, frame, kFrame);
    c.fill(0, 0, frame, out.height, kFrame);
    c.fill(out.width - frame, 0, frame, out.height, kFrame);
    c.text(pad * s, pad * s, 2 * s, "NAMCO x CAPCOM", kTitle);
    c.text(pad * s, (pad + 19) * s, s, "PC EDITION / PAUSED", kDim);
    c.fill(pad * s, 36 * s, out.width - 2 * pad * s, frame, kFrame);
    entry_x_ = out.x + pad * s;
    entry_y_ = out.y + 54 * s;
    entry_w_ = out.width - 2 * pad * s;
    entry_h_ = bar_h * s;
    const int left_w = entry_w_ / 3, gap = entry_h_ / 2;
    const int right_x = pad * s + left_w + gap;
    const int right_w = entry_w_ - left_w - gap;
    c.text(pad * s, 41 * s, s, "CATEGORIES", kTitle);
    c.text(right_x, 41 * s, s, kCategories[category_], kTitle);
    auto draw_row = [&](int index, int row, int x, int w) {
        const int y = 54 * s + row * entry_h_;
        const bool lit = !category_focus_ && index == selected_;
        c.fill(x, y, w, entry_h_ - s, lit ? kBar : (row % 2 ? rgba(23, 31, 46, 255) : rgba(29, 39, 56, 255)));
        if (lit) c.fill(x, y, 2 * s, entry_h_ - s, kTitle);
        std::string label = entry_text(index, values, quit_armed_);
        if (index == 10 && quit_armed_) label = "Confirm quit?";
        c.text(x + bar_pad * s, y + 4 * s, s, label, lit ? kBarText : kText);
        const std::string key = kKeys[index];
        c.text(x + w - (bar_pad + static_cast<int>(key.size()) * 6) * s, y + 4 * s, s, key, lit ? kBarDim : kDim);
    };
    for (int i = 0; i < 4; ++i) {
        const int y = 54 * s + i * entry_h_;
        c.fill(pad*s,y,left_w,entry_h_-s,i==category_ ? kBar : kPanel);
        c.text((pad+bar_pad)*s,y+4*s,s,kCategories[i],i==category_ ? kBarText : kText);
    }
    for (int i = 0; i < kCounts[category_]; ++i) draw_row(kGroups[category_][i], i, right_x, right_w);
    c.fill(pad * s, 182 * s, entry_w_, frame, kFrame);
    c.text(pad * s, 187 * s, s, "Enter: select   Esc: back   F1: resume   F3: HD", kDim);

}

void Menu::draw_note(int window_width, int window_height, const std::string &text, Picture &out) {
    const int pad = 5;
    const int units_w = 2 * pad + static_cast<int>(text.size()) * 6, units_h = 2 * pad + 8;
    const int s = std::clamp(std::min(window_height / 240, window_width * 9 / 10 / units_w), 1, 6);
    out.width = units_w * s;
    out.height = units_h * s;
    out.x = std::max(0, (window_width - out.width) / 2);
    out.y = std::max(0, window_height / 20);
    out.rgba.assign(static_cast<std::size_t>(out.width) * out.height, kPanel);
    Canvas c{out};
    const int frame = std::max(1, s / 2);
    c.fill(0, 0, out.width, frame, kFrame);
    c.fill(0, out.height - frame, out.width, frame, kFrame);
    c.fill(0, 0, frame, out.height, kFrame);
    c.fill(out.width - frame, 0, frame, out.height, kFrame);
    c.text(pad * s, pad * s, s, text, kTitle);
}

}  // namespace quickmenu
