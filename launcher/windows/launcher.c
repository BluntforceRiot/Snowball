// Snowball portable launcher. Only starts the companion game beside this file.
#define COBJMACROS
#define _WIN32_WINNT 0x0601
#include <windows.h>
#include <wincodec.h>
#include <shlwapi.h>
#include <wchar.h>

#define NAVY RGB(6,22,44)
#define MINT RGB(127,235,216)
#define CREAM RGB(255,248,228)
#define GOLD RGB(255,199,73)
enum { PLAY = 101, FULL, COMPAT };
static HFONT normal, bold, small;
static HBRUSH background;
static HWND play, full, compat;
static BOOL fullScreen, openGL;
static int width, artHeight;
static BITMAPINFO bitmap;
static void *pixels;
static int px(int n) { return MulDiv(n, width, 820); }

static void loadArt(HINSTANCE app) {
    HRSRC res = FindResourceW(app, MAKEINTRESOURCEW(2), RT_RCDATA);
    if (!res) return;
    const BYTE *data = LockResource(LoadResource(app, res));
    if (!data) return;
    IStream *stream = SHCreateMemStream(data, SizeofResource(app, res));
    if (!stream) return;
    IWICImagingFactory *factory = NULL;
    IWICBitmapDecoder *decoder = NULL;
    IWICBitmapFrameDecode *frame = NULL;
    IWICBitmapSource *source = NULL;
    UINT w, h;
    if (SUCCEEDED(CoCreateInstance(&CLSID_WICImagingFactory, NULL, CLSCTX_INPROC_SERVER,
                                  &IID_IWICImagingFactory, (void **)&factory)) &&
        SUCCEEDED(IWICImagingFactory_CreateDecoderFromStream(factory, stream, NULL,
                  WICDecodeMetadataCacheOnLoad, &decoder)) &&
        SUCCEEDED(IWICBitmapDecoder_GetFrame(decoder, 0, &frame)) &&
        SUCCEEDED(WICConvertBitmapSource(&GUID_WICPixelFormat32bppBGR,
                  (IWICBitmapSource *)frame, &source)) &&
        SUCCEEDED(IWICBitmapSource_GetSize(source, &w, &h)) && w && h && w <= 8192 && h <= 8192) {
        BITMAPINFOHEADER *hdr = &bitmap.bmiHeader;
        hdr->biSize = sizeof(*hdr);
        hdr->biWidth = (LONG)w;
        hdr->biHeight = -(LONG)h;
        hdr->biPlanes = 1;
        hdr->biBitCount = 32;
        pixels = malloc(w*h*4);
        if (pixels && FAILED(IWICBitmapSource_CopyPixels(source, NULL, w*4, w*h*4, pixels))) {
            free(pixels);
            pixels = NULL;
        }
    }
    if (source) IWICBitmapSource_Release(source);
    if (frame) IWICBitmapFrameDecode_Release(frame);
    if (decoder) IWICBitmapDecoder_Release(decoder);
    if (factory) IWICImagingFactory_Release(factory);
    IStream_Release(stream);
}

static void startGame(HWND window) {
    WCHAR folder[32768], path[32768], cmd[256];
    DWORD n = GetModuleFileNameW(NULL, folder, ARRAYSIZE(folder));
    if (!n || n >= ARRAYSIZE(folder)) goto missing;
    WCHAR *file = wcsrchr(folder, L'\\');
    if (!file) goto missing;
    file[1] = 0;
    if (wcslen(folder) + ARRAYSIZE(L"Snowball.exe") > ARRAYSIZE(path)) goto missing;
    wcscpy(path, folder);
    wcscat(path, L"Snowball.exe");
    if (GetFileAttributesW(path) == INVALID_FILE_ATTRIBUTES) goto missing;
    wcscpy(cmd, fullScreen ? L"Snowball.exe --fullscreen" : L"Snowball.exe --windowed");
    if (openGL) wcscat(cmd, L" --rendering-method gl_compatibility --rendering-driver opengl3");
    STARTUPINFOW startup = {0};
    PROCESS_INFORMATION proc;
    startup.cb = sizeof(startup);
    if (!CreateProcessW(path, cmd, NULL, NULL, FALSE, 0, NULL, folder, &startup, &proc)) {
        WCHAR text[512] = {0};
        if (!FormatMessageW(FORMAT_MESSAGE_FROM_SYSTEM | FORMAT_MESSAGE_IGNORE_INSERTS, NULL,
                            GetLastError(), 0, text, ARRAYSIZE(text), NULL))
            wcscpy(text, L"Could not start the game. Extract the entire ZIP and try again.");
        MessageBoxW(window, text, L"Snowball could not start", MB_ICONWARNING);
        return;
    }
    CloseHandle(proc.hThread);
    CloseHandle(proc.hProcess);
    DestroyWindow(window);
    return;
missing:
    MessageBoxW(window, L"Choose Extract All on the Snowball ZIP. Keep Snowball.exe and "
                L"Snowball Launcher.exe together in the same folder, then try again.",
                L"Snowball.exe was not found", MB_ICONWARNING);
}

static HFONT font(int size, int weight) {
    return CreateFontW(-px(size), 0, 0, 0, weight, FALSE, FALSE, FALSE, DEFAULT_CHARSET,
                       OUT_DEFAULT_PRECIS, CLIP_DEFAULT_PRECIS, CLEARTYPE_QUALITY,
                       DEFAULT_PITCH, L"Segoe UI");
}
static HWND button(HWND parent, int id, int x, int y, int w, int h, LPCWSTR title) {
    return CreateWindowW(L"BUTTON", title, WS_CHILD | WS_VISIBLE | WS_TABSTOP | BS_OWNERDRAW,
                         px(x), artHeight + px(y), px(w), px(h), parent,
                         (HMENU)(INT_PTR)id, GetModuleHandleW(NULL), NULL);
}
static void drawButton(const DRAWITEMSTRUCT *d) {
    HDC dc = d->hDC;
    int saved = SaveDC(dc);
    RECT r = d->rcItem;
    FillRect(dc, &r, background);
    BOOL action = d->CtlID == PLAY;
    BOOL active = d->CtlID == FULL ? fullScreen : openGL;
    BOOL focus = d->itemState & ODS_FOCUS;
    BOOL down = d->itemState & ODS_SELECTED;
    COLORREF fill = action ? (down ? RGB(247,160,56) : GOLD) : NAVY;
    COLORREF ink = action ? NAVY : (active ? MINT : CREAM);
    SelectObject(dc, GetStockObject(DC_BRUSH));
    SelectObject(dc, GetStockObject(DC_PEN));
    SetDCBrushColor(dc, fill);
    SetDCPenColor(dc, fill);
    if (action) {
        RoundRect(dc, 0, 0, r.right, r.bottom, px(24), px(24));
        int x = px(29), y = r.bottom/2;
        POINT tri[] = {{x,y-px(9)}, {x+px(14),y}, {x,y+px(9)}};
        SetDCBrushColor(dc, NAVY);
        SetDCPenColor(dc, NAVY);
        Polygon(dc,tri,3);
        r.left += px(24);
    } else {
        int x = px(7), y = (r.bottom-px(20))/2;
        SetDCPenColor(dc, active ? MINT : RGB(169,194,212));
        SetDCBrushColor(dc, active ? MINT : NAVY);
        RoundRect(dc,x,y,x+px(20),y+px(20),px(6),px(6));
        if (active) {
            HPEN pen = CreatePen(PS_SOLID, max(2,px(2)), NAVY);
            HGDIOBJ old = SelectObject(dc, pen);
            MoveToEx(dc,x+px(4),y+px(10),NULL);
            LineTo(dc,x+px(9),y+px(15));
            LineTo(dc,x+px(16),y+px(5));
            SelectObject(dc,old);
            DeleteObject(pen);
        }
        r.left += px(36);
    }
    SelectObject(dc, action ? bold : normal);
    SetBkMode(dc,TRANSPARENT);
    SetTextColor(dc,ink);
    WCHAR label[64];
    GetWindowTextW(d->hwndItem,label,ARRAYSIZE(label));
    DrawTextW(dc,label,-1,&r,DT_SINGLELINE | DT_VCENTER | (action ? DT_CENTER : DT_LEFT));
    if (focus) {
        r = d->rcItem;
        InflateRect(&r,-px(4),-px(4));
        SetTextColor(dc,RGB(255,255,255));
        SetBkColor(dc,RGB(0,0,0));
        DrawFocusRect(dc,&r);
    }
    RestoreDC(dc,saved);
}
static LRESULT CALLBACK handle(HWND hwnd, UINT msg, WPARAM wp, LPARAM lp) {
    switch (msg) {
    case WM_CREATE:
        play = button(hwnd,PLAY,538,25,252,68,L"Play Snowball");
        full = button(hwnd,FULL,24,14,153,48,L"Full screen");
        compat = button(hwnd,COMPAT,190,14,256,48,L"Compatibility mode");
        return play && full && compat ? 0 : -1;
    case WM_DRAWITEM:
        drawButton((DRAWITEMSTRUCT *)lp);
        return TRUE;
    case WM_PAINT: {
        PAINTSTRUCT ps;
        HDC dc = BeginPaint(hwnd,&ps);
        SetBkMode(dc,TRANSPARENT);
        SetTextColor(dc,CREAM);
        if (pixels) {
            SetStretchBltMode(dc,HALFTONE);
            SetBrushOrgEx(dc,0,0,NULL);
            StretchDIBits(dc,0,0,width,artHeight,0,0,bitmap.bmiHeader.biWidth,
                          -bitmap.bmiHeader.biHeight,pixels,&bitmap,DIB_RGB_COLORS,SRCCOPY);
        } else {
            RECT area = {0,0,width,artHeight};
            SelectObject(dc,bold);
            DrawTextW(dc,L"Snowball",-1,&area,DT_SINGLELINE|DT_CENTER|DT_VCENTER);
        }
        SetTextColor(dc,RGB(180,208,223));
        SelectObject(dc,small);
        RECT hint = {px(31),artHeight+px(62),px(528),artHeight+px(101)};
        DrawTextW(dc,L"Try compatibility mode (OpenGL) if the game won’t open.",-1,&hint,
                  DT_LEFT | DT_WORDBREAK);
        EndPaint(hwnd,&ps);
        return 0;
    }
    case WM_COMMAND:
        if (HIWORD(wp) != BN_CLICKED) break;
        switch (LOWORD(wp)) {
        case IDOK: case PLAY: startGame(hwnd); break;
        case IDCANCEL: DestroyWindow(hwnd); break;
        case FULL: fullScreen = !fullScreen; InvalidateRect(full,NULL,TRUE); break;
        case COMPAT: openGL = !openGL; InvalidateRect(compat,NULL,TRUE); break;
        }
        return 0;
    case WM_DESTROY: PostQuitMessage(0); return 0;
    }
    return DefWindowProcW(hwnd,msg,wp,lp);
}
int WINAPI wWinMain(HINSTANCE app, HINSTANCE prev, PWSTR cmd, int show) {
    (void)prev; (void)cmd;
    SetProcessDPIAware();
    RECT area;
    SystemParametersInfoW(SPI_GETWORKAREA,0,&area,0);
    HDC screen = GetDC(NULL);
    int dpi = GetDeviceCaps(screen,LOGPIXELSX);
    ReleaseDC(NULL,screen);
    int available = min(area.right-area.left-40, MulDiv(area.bottom-area.top-80,820,526));
    width = min(MulDiv(820,dpi,96),available);
    artHeight = width/2;
    HRESULT com = CoInitialize(NULL);
    if (SUCCEEDED(com)) loadArt(app);
    background = CreateSolidBrush(NAVY);
    normal = font(18,FW_SEMIBOLD);
    bold = font(24,FW_BOLD);
    small = font(15,FW_NORMAL);
    WNDCLASSW wc = {0};
    wc.lpfnWndProc = handle;
    wc.hInstance = app;
    wc.hIcon = LoadIconW(app,MAKEINTRESOURCEW(1));
    wc.hCursor = LoadCursorW(NULL,IDC_ARROW);
    wc.hbrBackground = background;
    wc.lpszClassName = L"SnowballLauncher";
    if (!RegisterClassW(&wc)) return 1;
    DWORD style = WS_CAPTION | WS_SYSMENU | WS_MINIMIZEBOX | WS_CLIPCHILDREN;
    RECT box = {0,0,width,artHeight+px(116)};
    AdjustWindowRect(&box,style,FALSE);
    int w = box.right-box.left, h = box.bottom-box.top;
    HWND hwnd = CreateWindowW(wc.lpszClassName,L"Snowball",style,
                (area.left+area.right-w)/2,(area.top+area.bottom-h)/2,w,h,NULL,NULL,app,NULL);
    if (!hwnd) return 1;
    ShowWindow(hwnd,show);
    SetFocus(play);
    MSG m;
    while (GetMessageW(&m,NULL,0,0) > 0) {
        if (m.message == WM_KEYDOWN && (m.wParam == VK_ESCAPE || m.wParam == VK_RETURN)) {
            PostMessageW(hwnd,WM_COMMAND,m.wParam == VK_ESCAPE ? IDCANCEL : PLAY,0);
        } else if (!IsDialogMessageW(hwnd,&m)) {
            TranslateMessage(&m);
            DispatchMessageW(&m);
        }
    }
    free(pixels);
    DeleteObject(normal); DeleteObject(bold); DeleteObject(small); DeleteObject(background);
    if (SUCCEEDED(com)) CoUninitialize();
    return 0;
}
