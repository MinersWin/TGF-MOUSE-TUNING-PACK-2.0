# Raw mouse counter for the TGF test window.
if (-not ('TgfRawMouse' -as [type])) {
    Add-Type -ReferencedAssemblies System.Windows.Forms @"
using System;
using System.Runtime.InteropServices;
using System.Windows.Forms;

public class TgfRawMouse : NativeWindow {
    public int Dx;
    public int Dy;
    public int Packets;
    int lastAbsX;
    int lastAbsY;
    bool haveAbs;
    const int WM_INPUT = 0x00FF;
    const int RID_INPUT = 0x10000003;
    const int RIM_TYPEMOUSE = 0;
    const int RIDEV_INPUTSINK = 0x00000100;

    [StructLayout(LayoutKind.Sequential)]
    struct RAWINPUTDEVICE {
        public ushort usUsagePage;
        public ushort usUsage;
        public int dwFlags;
        public IntPtr hwndTarget;
    }

    [StructLayout(LayoutKind.Sequential)]
    struct RAWINPUTHEADER {
        public int dwType;
        public int dwSize;
        public IntPtr hDevice;
        public IntPtr wParam;
    }

    [StructLayout(LayoutKind.Explicit)]
    struct RAWMOUSE {
        [FieldOffset(0)] public ushort usFlags;
        [FieldOffset(4)] public uint ulButtons;
        [FieldOffset(4)] public ushort usButtonFlags;
        [FieldOffset(6)] public ushort usButtonData;
        [FieldOffset(8)] public uint ulRawButtons;
        [FieldOffset(12)] public int lLastX;
        [FieldOffset(16)] public int lLastY;
        [FieldOffset(20)] public uint ulExtraInformation;
    }

    [DllImport("user32.dll")]
    static extern bool RegisterRawInputDevices(RAWINPUTDEVICE[] pRawInputDevices, uint uiNumDevices, uint cbSize);

    [DllImport("user32.dll")]
    static extern uint GetRawInputData(IntPtr hRawInput, uint uiCommand, IntPtr pData, ref uint pcbSize, uint cbSizeHeader);

    public void Start(IntPtr hwnd) {
        AssignHandle(hwnd);
        RAWINPUTDEVICE[] rid = new RAWINPUTDEVICE[1];
        rid[0].usUsagePage = 0x01;
        rid[0].usUsage = 0x02;
        rid[0].dwFlags = RIDEV_INPUTSINK;
        rid[0].hwndTarget = hwnd;
        RegisterRawInputDevices(rid, 1, (uint)Marshal.SizeOf(typeof(RAWINPUTDEVICE)));
    }

    public void Reset() {
        Dx = 0;
        Dy = 0;
        Packets = 0;
        haveAbs = false;
    }

    public int Distance() {
        return (int)Math.Round(Math.Sqrt((Dx * Dx) + (Dy * Dy)));
    }

    protected override void WndProc(ref Message m) {
        if (m.Msg == WM_INPUT) {
            uint size = 0;
            uint headerSize = (uint)Marshal.SizeOf(typeof(RAWINPUTHEADER));
            GetRawInputData(m.LParam, RID_INPUT, IntPtr.Zero, ref size, headerSize);
            if (size > 0) {
                IntPtr buffer = Marshal.AllocHGlobal((int)size);
                try {
                    if (GetRawInputData(m.LParam, RID_INPUT, buffer, ref size, headerSize) == size) {
                        RAWINPUTHEADER header = (RAWINPUTHEADER)Marshal.PtrToStructure(buffer, typeof(RAWINPUTHEADER));
                        if (header.dwType == RIM_TYPEMOUSE) {
                            IntPtr mousePtr = new IntPtr(buffer.ToInt64() + headerSize);
                            RAWMOUSE mouse = (RAWMOUSE)Marshal.PtrToStructure(mousePtr, typeof(RAWMOUSE));
                            int dx = mouse.lLastX;
                            int dy = mouse.lLastY;
                            if ((mouse.usFlags & 0x01) != 0) {
                                if (haveAbs) {
                                    dx = mouse.lLastX - lastAbsX;
                                    dy = mouse.lLastY - lastAbsY;
                                } else {
                                    dx = 0;
                                    dy = 0;
                                }
                                lastAbsX = mouse.lLastX;
                                lastAbsY = mouse.lLastY;
                                haveAbs = true;
                            }
                            Dx += dx;
                            Dy += dy;
                            Packets++;
                        }
                    }
                } finally {
                    Marshal.FreeHGlobal(buffer);
                }
            }
        }
        base.WndProc(ref m);
    }
}
"@
}
