// box.c - test aid: stands in for Windows' own "No Disk" box. Runs outside Notepad++, so Notepad++ loses and regains the focus.
#include <windows.h>
int WINAPI WinMain(HINSTANCE a,HINSTANCE b,LPSTR c,int d){ MessageBoxW(0,L"There is no disk in the drive. Please insert a disk into drive A:.",L"No Disk",MB_CANCELTRYCONTINUE|MB_ICONERROR|MB_SYSTEMMODAL|MB_SETFOREGROUND); return 0; }
