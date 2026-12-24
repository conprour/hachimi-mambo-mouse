#undef _WIN32_WINNT
#define _WIN32_WINNT 0x0a00
#define COBJMACROS
#define UNICODE
#define _UNICODE
#include <windows.h>
#include <initguid.h>
#include <wincodec.h>
#include <stdlib.h>
#include "player.h"

static Player pet = {.frame = -1};
static IWICImagingFactory *factory;
static BYTE *data;
static DWORD dataSize;
static SIZE size;
static HDC surface;
static HBITMAP dib;
static HGDIOBJ oldBitmap;
static BYTE *pixels;
static bool smallSize, pressed, inMenu, testing;
static POINT startMouse, origin;
static LARGE_INTEGER frequency;

static int64_t millis(void) {
    LARGE_INTEGER t;
    QueryPerformanceCounter(&t);
    return t.QuadPart * 1000 / frequency.QuadPart;
}

// Cache only recent scaled frames, so high DPI doesn't multiply the entire asset set.
typedef struct { int frame; BYTE *bytes; } Tile;
static Tile cache[12];
static unsigned cursor;
static void clearSurface(void) {
    for (size_t i = 0; i < ARRAYSIZE(cache); ++i) {
        free(cache[i].bytes);
        cache[i].bytes = NULL;
    }
    if (oldBitmap) SelectObject(surface, oldBitmap);
    if (dib) DeleteObject(dib);
    oldBitmap = dib = NULL;
}

static bool resizeSurface(UINT dpi) {
    clearSurface();
    size.cx = MulDiv(smallSize ? 127 : 192, dpi, 96);
    size.cy = MulDiv(smallSize ? 137 : 208, dpi, 96);
    BITMAPINFO info = {0};
    info.bmiHeader.biSize = sizeof(BITMAPINFOHEADER);
    info.bmiHeader.biWidth = size.cx;
    info.bmiHeader.biHeight = -size.cy;
    info.bmiHeader.biPlanes = 1;
    info.bmiHeader.biBitCount = 32;
    dib = CreateDIBSection(surface, &info, DIB_RGB_COLORS, (void **)&pixels, NULL, 0);
    if (!dib) return false;
    oldBitmap = SelectObject(surface, dib);
    return oldBitmap != NULL;
}

static BYTE *decode(int index) {
    for (size_t i = 0; i < ARRAYSIZE(cache); ++i)
        if (cache[i].bytes && cache[i].frame == index) return cache[i].bytes;
    const Picture *pic = pictures + index;
    if ((DWORD)(pic->offset + pic->length) > dataSize) return NULL;
    IWICStream *stream = NULL;
    IWICBitmapDecoder *decoder = NULL;
    IWICBitmapFrameDecode *frame = NULL;
    IWICBitmapSource *source = NULL;
    IWICBitmapScaler *scaler = NULL;
    BYTE *result = NULL;
    UINT stride = size.cx * 4, length = stride * size.cy;
    Tile *slot = &cache[cursor++ % ARRAYSIZE(cache)];
    if (!slot->bytes) slot->bytes = malloc(length);
    if (!slot->bytes) return NULL;
    slot->frame = -1;
#define TRY(call) if (FAILED(call)) goto done
    TRY(IWICImagingFactory_CreateStream(factory, &stream));
    TRY(IWICStream_InitializeFromMemory(stream, data + pic->offset, pic->length));
    TRY(IWICImagingFactory_CreateDecoderFromStream(factory, (IStream *)stream, NULL,
                                                  WICDecodeMetadataCacheOnLoad, &decoder));
    TRY(IWICBitmapDecoder_GetFrame(decoder, 0, &frame));
    TRY(WICConvertBitmapSource(&GUID_WICPixelFormat32bppPBGRA, (IWICBitmapSource *)frame, &source));
    TRY(IWICImagingFactory_CreateBitmapScaler(factory, &scaler));
    TRY(IWICBitmapScaler_Initialize(scaler, source, size.cx, size.cy, WICBitmapInterpolationModeFant));
    TRY(IWICBitmapScaler_CopyPixels(scaler, NULL, stride, length, slot->bytes));
    slot->frame = index;
    result = slot->bytes;
done:
    if (scaler) IWICBitmapScaler_Release(scaler);
    if (source) IWICBitmapSource_Release(source);
    if (frame) IWICBitmapFrameDecode_Release(frame);
    if (decoder) IWICBitmapDecoder_Release(decoder);
    if (stream) IWICStream_Release(stream);
    return result;
#undef TRY
}

static bool draw(HWND hwnd, int64_t now) {
    BYTE *current = decode(pet.frame);
    if (!current) return false;
    int length = size.cx * size.cy * 4;
    if (pet.fadeFrom >= 0 && now - pet.fadeStart < 95) {
        // Save the destination before decoding the previous frame can evict it.
        memcpy(pixels, current, length);
        BYTE *old = decode(pet.fadeFrom);
        if (!old) return false;
        double t = (now - pet.fadeStart) / 95.0;
        int weight = (int)(256 * t * t * (3 - 2 * t));
        for (int i = 0; i < length; ++i)
            pixels[i] = (old[i] * (256 - weight) + pixels[i] * weight + 128) >> 8;
    } else {
        pet.fadeFrom = -1;
        memcpy(pixels, current, length);
    }
    POINT zero = {0};
    BLENDFUNCTION blend = {AC_SRC_OVER, 0, 255, AC_SRC_ALPHA};
    return UpdateLayeredWindow(hwnd, NULL, NULL, &size, surface, &zero, 0, &blend, ULW_ALPHA);
}

static void failure(HWND hwnd) {
    if (!testing) MessageBoxW(hwnd, L"无法显示鼠鼠，请检查安装包是否完整。", L"鼠鼠", MB_ICONERROR);
    PostQuitMessage(1);
}

static bool inside(HWND hwnd, POINT p) {
    RECT rect;
    GetWindowRect(hwnd, &rect);
    return PtInRect(&rect, p);
}

static void refresh(HWND hwnd) {
    int64_t now = millis();
    if (now >= pet.deadline) advance(&pet, now);
    if (!draw(hwnd, now)) { failure(hwnd); return; }
    int64_t delay = pet.deadline - millis();
    if (pet.fadeFrom >= 0 && delay > 15) delay = 15;
    if (!SetTimer(hwnd, 1, delay > 0 ? (UINT)delay : 1, NULL)) failure(hwnd);
}

static void moveTo(HWND hwnd, int x, int y, bool clamp) {
    if (clamp) {
        RECT bounds = {x, y, x + size.cx, y + size.cy};
        MONITORINFO monitor = {.cbSize = sizeof(monitor)};
        if (GetMonitorInfoW(MonitorFromRect(&bounds, MONITOR_DEFAULTTONEAREST), &monitor)) {
            RECT r = monitor.rcWork;
            x = max(r.left, min(x, r.right - size.cx));
            y = max(r.top, min(y, r.bottom - size.cy));
        }
    }
    SetWindowPos(hwnd, HWND_TOPMOST, x, y, 0, 0, SWP_NOSIZE | SWP_NOACTIVATE);
}

enum { CMD_LOOP = 50, CMD_NEW, CMD_CLASSIC, CMD_SIZE, CMD_QUIT };
static void menu(HWND hwnd, POINT pt) {
    HMENU m = CreatePopupMenu();
    if (!m) return;
    const struct { int id; LPCWSTR label; } items[] = {
        {talk(&pet)+1,L"讲道理"}, {DANCE+1,L"跳一支舞"}, {CMD_LOOP,L"循环跳舞"},
        {idle(&pet)+1,L"休息"}, {WAVING+1,L"打招呼"}, {JUMPING+1,L"蹦一下"},
        {WAITING+1,L"摊手"}, {RUNNING+1,L"打拍子"}, {REVIEW+1,L"仔细看"}, {FAILED+1,L"泄气"},
        {0,NULL}, {CMD_NEW,L"原 GIF 讲解"}, {CMD_CLASSIC,L"5.0 讲解"}, {0,NULL},
        {CMD_SIZE,L"切换大小"}, {0,NULL}, {CMD_QUIT,L"退出鼠鼠"}
    };
    for (size_t i = 0; i < ARRAYSIZE(items); ++i) {
        int id = items[i].id;
        UINT flags = id ? MF_STRING : MF_SEPARATOR;
        if ((id == CMD_LOOP && pet.loop) || id == (pet.classic ? CMD_CLASSIC : CMD_NEW))
            flags |= MF_CHECKED;
        AppendMenuW(m, flags, id, items[i].label);
    }
    inMenu = true;
    SetForegroundWindow(hwnd);
    int id = TrackPopupMenu(m, TPM_RETURNCMD | TPM_RIGHTBUTTON | TPM_NONOTIFY,
                            pt.x, pt.y, 0, hwnd, NULL);
    DestroyMenu(m);
    inMenu = false;
    PostMessageW(hwnd, WM_NULL, 0, 0);
    GetCursorPos(&pt);
    int64_t now = millis();
    hover(&pet, inside(hwnd, pt), now);
    if (pet.hovering) SetTimer(hwnd, 2, 40, NULL);
    if (id == CMD_QUIT) { DestroyWindow(hwnd); return; }
    if (id == CMD_SIZE) {
        RECT r;
        GetWindowRect(hwnd, &r);
        smallSize = !smallSize;
        if (!resizeSurface(GetDpiForWindow(hwnd))) { failure(hwnd); return; }
        moveTo(hwnd, (r.left + r.right - size.cx) / 2, r.bottom - size.cy, true);
    } else if (id == CMD_LOOP) toggleLoop(&pet, now);
    else if (id) {
        pet.loop = false;
        if (id == CMD_NEW || id == CMD_CLASSIC) {
            pet.classic = id == CMD_CLASSIC;
            play(&pet, talk(&pet), now);
        } else play(&pet, (enum Action)(id - 1), now);
    }
    refresh(hwnd);
}

static LRESULT CALLBACK process(HWND hwnd, UINT msg, WPARAM wp, LPARAM lp) {
    POINT pt;
    RECT r;
    switch (msg) {
    case WM_MOUSEACTIVATE: return MA_NOACTIVATE;
    case WM_TIMER:
        if (wp == 1) refresh(hwnd);
        if (wp == 2 && !inMenu && !pressed && GetCursorPos(&pt) && !inside(hwnd, pt)) {
            KillTimer(hwnd, 2);
            hover(&pet, false, millis());
            refresh(hwnd);
        }
        return 0;
    case WM_MOUSEMOVE:
        if (inMenu) return 0;
        GetCursorPos(&pt);
        if (pressed) {
            int dx = pt.x - startMouse.x, dy = pt.y - startMouse.y;
            if (!pet.dragging && abs(dx) <= 4 && abs(dy) <= 4) return 0;
            drag(&pet, dx < 0, millis());
            moveTo(hwnd, origin.x + dx, origin.y + dy, false);
            refresh(hwnd);
        } else if (!pet.hovering) {
            hover(&pet, true, millis());
            // Transparent pixels can move under the cursor as the arms move.
            SetTimer(hwnd, 2, 40, NULL);
            refresh(hwnd);
        }
        return 0;
    case WM_LBUTTONDOWN:
        GetCursorPos(&startMouse);
        GetWindowRect(hwnd, &r);
        origin = (POINT){r.left, r.top};
        pressed = true;
        SetCapture(hwnd);
        return 0;
    case WM_LBUTTONUP:
    case WM_CAPTURECHANGED:
        if (!pressed) return 0;
        pressed = false;
        if (GetCapture() == hwnd) ReleaseCapture();
        if (pet.dragging) {
            GetWindowRect(hwnd, &r);
            moveTo(hwnd, r.left, r.top, true);
        }
        GetCursorPos(&pt);
        hover(&pet, inside(hwnd, pt), millis());
        if (pet.hovering) SetTimer(hwnd, 2, 40, NULL);
        if (pet.dragging) drop(&pet, millis());
        else if (msg == WM_LBUTTONUP) click(&pet, millis());
        refresh(hwnd);
        return 0;
    case WM_RBUTTONUP:
        if (!pressed && !inMenu) { GetCursorPos(&pt); menu(hwnd, pt); }
        return 0;
    case WM_DPICHANGED:
        if (!surface || pet.frame < 0) break;
        if (!resizeSurface(LOWORD(wp))) { failure(hwnd); return 0; }
        r = *(RECT *)lp;
        moveTo(hwnd, r.left, r.top, !pet.dragging);
        refresh(hwnd);
        return 0;
    case WM_DISPLAYCHANGE:
        GetWindowRect(hwnd, &r);
        moveTo(hwnd, r.left, r.top, true);
        return 0;
    case WM_DESTROY: PostQuitMessage(0); return 0;
    }
    return DefWindowProcW(hwnd, msg, wp, lp);
}

int WINAPI WinMain(HINSTANCE instance, HINSTANCE prev, LPSTR args, int show) {
    (void)prev; (void)show;
    testing = strcmp(args, "--check") == 0;
    QueryPerformanceFrequency(&frequency);
    HRSRC resource = FindResourceW(instance, MAKEINTRESOURCE(101), RT_RCDATA);
    if (!resource || !(data = LockResource(LoadResource(instance, resource)))) return 1;
    dataSize = SizeofResource(instance, resource);
    if (FAILED(CoInitializeEx(NULL, COINIT_APARTMENTTHREADED))) return 2;
    if (FAILED(CoCreateInstance(&CLSID_WICImagingFactory, NULL, CLSCTX_INPROC_SERVER,
                                &IID_IWICImagingFactory, (void **)&factory))) return 3;
    WNDCLASSW wc = {.lpfnWndProc = process, .hInstance = instance, .lpszClassName = L"ShushuPet51",
        .hIcon = LoadIconW(instance, MAKEINTRESOURCE(1)), .hCursor = LoadCursorW(NULL, IDC_HAND)};
    if (!RegisterClassW(&wc)) return 4;
    RECT work;
    if (!SystemParametersInfoW(SPI_GETWORKAREA, 0, &work, 0)) return 5;
    HWND hwnd = CreateWindowExW(WS_EX_LAYERED | WS_EX_TOOLWINDOW | WS_EX_TOPMOST | WS_EX_NOACTIVATE,
        wc.lpszClassName, L"哈基米曼波鼠鼠", WS_POPUP, work.left, work.top, 192, 208,
        NULL, NULL, instance, NULL);
    if (!hwnd || !(surface = CreateCompatibleDC(NULL)) || !resizeSurface(GetDpiForWindow(hwnd))) return 6;
    moveTo(hwnd, work.right - size.cx - 30, work.bottom - size.cy - 20, true);
    play(&pet, idle(&pet), millis());
    if (testing) {
        for (size_t i = 0; i < ARRAYSIZE(pictures); ++i) if (!decode(i)) return 7;
        if (!draw(hwnd, millis())) return 8;
        smallSize = true;
        if (!resizeSurface(144) || !draw(hwnd, millis())) return 9;
        DestroyWindow(hwnd);
    } else {
        refresh(hwnd);
        ShowWindow(hwnd, SW_SHOWNOACTIVATE);
    }
    MSG msg;
    int status;
    while ((status = GetMessageW(&msg, NULL, 0, 0)) > 0) {
        TranslateMessage(&msg);
        DispatchMessageW(&msg);
    }
    clearSurface();
    DeleteDC(surface);
    IWICImagingFactory_Release(factory);
    CoUninitialize();
    return status < 0 ? 10 : (int)msg.wParam;
}
