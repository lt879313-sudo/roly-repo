import glob,hashlib,os,subprocess,gzip,bz2
out=""
for f in sorted(glob.glob("debs/*.deb")):
    d=open(f,"rb").read()
    c=subprocess.check_output(["dpkg-deb","-f",f]).decode().strip()
    out+=f"{c}\nFilename: {f}\nSize: {len(d)}\nMD5sum: {hashlib.md5(d).hexdigest()}\nSHA1: {hashlib.sha1(d).hexdigest()}\nSHA256: {hashlib.sha256(d).hexdigest()}\n\n"
open("Packages","w").write(out)
open("Packages.gz","wb").write(gzip.compress(out.encode()))
open("Packages.bz2","wb").write(bz2.compress(out.encode()))
