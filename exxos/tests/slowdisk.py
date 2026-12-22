# slowdisk.py - fake drive that needs 7 seconds to spin up. Run by hand: slowdisk.py <mountpoint>. Serves one file, SLOW.TXT.
# Creating /tmp/asleep makes it sleep on the next access to that file. Used by slowtest.sh.
import os,sys,time,stat,errno,threading
from fuse import FUSE,Operations,FuseOSError
D=b'text from the slow drive\r\n'; L=threading.Lock()
def spin():
    with L:
        if os.path.exists('/tmp/asleep'): time.sleep(7); os.remove('/tmp/asleep')
class S(Operations):
    def getattr(s,p,fh=None):
        if p=='/': return dict(st_mode=stat.S_IFDIR|0o755,st_nlink=2)
        if p.lower()!='/slow.txt': raise FuseOSError(errno.ENOENT)
        spin(); return dict(st_mode=stat.S_IFREG|0o644,st_nlink=1,st_size=len(D),st_mtime=1.7e9,st_ctime=1.7e9,st_atime=1.7e9)
    def readdir(s,p,fh): spin(); return ['.','..','SLOW.TXT']
    def read(s,p,n,o,fh): spin(); return D[o:o+n]
FUSE(S(),sys.argv[1],foreground=True,attr_timeout=0,entry_timeout=0)
