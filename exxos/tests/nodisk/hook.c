// hook.c - test aid. Loaded into Notepad++ by launch.c. Makes A: act as a floppy drive with no disk while nd\EMPTY exists.
// Every open or attribute query of A: then fails with "no media". If the calling thread and process have not switched the critical
// error boxes off, it first shows a "No Disk" box from another process (box.exe) and waits for it, as Windows does.
// Writes one line per access to nd\log.txt: SHOWN or quiet, the call and the path.
#include <windows.h>
#include <winternl.h>
#include <stdio.h>
#define DIR L"Z:\\home\\claude\\npp\\nd\\"
#define NOMEDIA ((NTSTATUS)0xC0000013)
typedef NTSTATUS (NTAPI *CF)(PHANDLE,ACCESS_MASK,POBJECT_ATTRIBUTES,PIO_STATUS_BLOCK,PLARGE_INTEGER,ULONG,ULONG,ULONG,ULONG,PVOID,ULONG);
typedef NTSTATUS (NTAPI *OF)(PHANDLE,ACCESS_MASK,POBJECT_ATTRIBUTES,PIO_STATUS_BLOCK,ULONG,ULONG);
typedef NTSTATUS (NTAPI *QA)(POBJECT_ATTRIBUTES,PVOID);
static CF oCF; static OF oOF; static QA oQA,oQF; static __thread int inside;
static int refuse(POBJECT_ATTRIBUTES a,const char*fn){
  if(inside||!a||!a->ObjectName||!a->ObjectName->Buffer||a->ObjectName->Length<12) return 0;
  const WCHAR*p=a->ObjectName->Buffer; int n=a->ObjectName->Length/2;
  if(!(p[0]=='\\'&&p[1]=='?'&&p[2]=='?'&&p[3]=='\\'&&(p[4]=='A'||p[4]=='a')&&p[5]==':')) return 0;
  inside=1; int r=0; DWORD e=GetLastError();
  if(GetFileAttributesW(DIR L"EMPTY")!=INVALID_FILE_ATTRIBUTES){ r=1;
    int quiet=(GetErrorMode()|GetThreadErrorMode())&SEM_FAILCRITICALERRORS; FILE*f=_wfopen(DIR L"log.txt",L"a");
    if(f){fprintf(f,"%lu t%lu %s %s %.*ls\n",GetTickCount(),GetCurrentThreadId(),quiet?"quiet":"SHOWN",fn,n,p);fclose(f);}
    Sleep(GetFileAttributesW(DIR L"SLOW")!=INVALID_FILE_ATTRIBUTES?1000:0); // an empty drive takes a moment to say so
    if(!quiet){ STARTUPINFOW s={sizeof s}; PROCESS_INFORMATION q; WCHAR c[]=L"\"Z:\\home\\claude\\npp\\nd\\box.exe\"";
      if(CreateProcessW(0,c,0,0,0,0,0,0,&s,&q)){WaitForSingleObject(q.hProcess,INFINITE);CloseHandle(q.hProcess);CloseHandle(q.hThread);} } }
  SetLastError(e); inside=0; return r; }
static NTSTATUS NTAPI hCF(PHANDLE h,ACCESS_MASK m,POBJECT_ATTRIBUTES a,PIO_STATUS_BLOCK i,PLARGE_INTEGER s,ULONG x,ULONG y,ULONG z,ULONG o,PVOID b,ULONG l){return refuse(a,"open/create")?NOMEDIA:oCF(h,m,a,i,s,x,y,z,o,b,l);}
static NTSTATUS NTAPI hOF(PHANDLE h,ACCESS_MASK m,POBJECT_ATTRIBUTES a,PIO_STATUS_BLOCK i,ULONG x,ULONG o){return refuse(a,"open")?NOMEDIA:oOF(h,m,a,i,x,o);}
static NTSTATUS NTAPI hQA(POBJECT_ATTRIBUTES a,PVOID b){return refuse(a,"attributes")?NOMEDIA:oQA(a,b);}
static NTSTATUS NTAPI hQF(POBJECT_ATTRIBUTES a,PVOID b){return refuse(a,"attributes")?NOMEDIA:oQF(a,b);}
static void patch(const char*mod){ BYTE*b=(BYTE*)GetModuleHandleA(mod); if(!b)return;
  IMAGE_NT_HEADERS*n=(void*)(b+((IMAGE_DOS_HEADER*)b)->e_lfanew); DWORD r=n->OptionalHeader.DataDirectory[1].VirtualAddress; if(!r)return;
  for(IMAGE_IMPORT_DESCRIPTOR*d=(void*)(b+r);d->Name;d++){ void**t=(void**)(b+d->FirstThunk); for(;*t;t++){
    void*w=*t==(void*)oCF?(void*)hCF:*t==(void*)oOF?(void*)hOF:*t==(void*)oQA?(void*)hQA:*t==(void*)oQF?(void*)hQF:0;
    if(w){DWORD o;VirtualProtect(t,8,PAGE_READWRITE,&o);*t=w;VirtualProtect(t,8,o,&o);} } } }
BOOL WINAPI DllMain(HINSTANCE h,DWORD why,LPVOID x){ if(why==DLL_PROCESS_ATTACH){ HMODULE n=GetModuleHandleA("ntdll");
  oCF=(void*)GetProcAddress(n,"NtCreateFile");oOF=(void*)GetProcAddress(n,"NtOpenFile");oQA=(void*)GetProcAddress(n,"NtQueryAttributesFile");oQF=(void*)GetProcAddress(n,"NtQueryFullAttributesFile");
  const char*m[]={"kernelbase","kernel32","shell32","shlwapi","comdlg32","ucrtbase","msvcrt",0}; for(int i=0;m[i];i++)patch(m[i]); } return TRUE; }
