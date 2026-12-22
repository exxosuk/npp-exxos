// launch.c - test aid: starts <exe> [file] with hook.dll loaded before it runs.
#include <windows.h>
int wmain(int c,wchar_t**v){ STARTUPINFOW s={sizeof s}; PROCESS_INFORMATION p; wchar_t l[1024]; wsprintfW(l,L"\"%s\" %s",v[1],c>2?v[2]:L"");
 if(!CreateProcessW(0,l,0,0,0,CREATE_SUSPENDED,0,0,&s,&p))return 1; wchar_t d[]=L"Z:\\home\\claude\\npp\\nd\\hook.dll";
 void*m=VirtualAllocEx(p.hProcess,0,sizeof d,MEM_COMMIT,PAGE_READWRITE); WriteProcessMemory(p.hProcess,m,d,sizeof d,0);
 HANDLE t=CreateRemoteThread(p.hProcess,0,0,(void*)LoadLibraryW,m,0,0); WaitForSingleObject(t,INFINITE); DWORD r=0;GetExitCodeThread(t,&r); ResumeThread(p.hThread); return r?0:2; }
