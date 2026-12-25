"""Python 3.9+. Check the fixed set, or restore missing Debian sources using HTTPS."""
from pathlib import Path as P
import csv,hashlib,os,re,subprocess as sp,sys,collections,concurrent.futures as cf
D=P(__file__).resolve().parent
def require(cond,msg):
 if not cond:raise ValueError(msg)
def sha(path):
 h=hashlib.sha256()
 with path.open('rb') as stream:
  for part in iter(lambda:stream.read(1<<20),b''):h.update(part)
 return h.hexdigest()
def rows(name):
 with (D/name).open(encoding='utf-8') as f:return list(csv.DictReader(f,delimiter='\t'))
def key(r):return (r['source'],r['version'])
def path(r):return r['archive']+'/'+r['path']
def urls(r):
 for u in dict.fromkeys((r['verified_url'],r['mirror_url'],r['snapshot_url'])):
  require(re.fullmatch(r'https://(deb[.]debian[.]org|security[.]debian[.]org|mirrors[.]ustc[.]edu[.]cn|mirrors[.]tuna[.]tsinghua[.]edu[.]cn|snapshot[.]debian[.]org)/[A-Za-z0-9+~_./-]+',u) and u.endswith('/'+r['path']),u)
  yield u
def good(p,r):return p.is_file() and p.stat().st_size==int(r['bytes']) and sha(p)==r['sha256']
def fetch(r):
 k=path(r);p=D/k
 if good(p,r):return
 p.parent.mkdir(parents=True,exist_ok=True)
 require(not p.exists(),k+' is damaged. Move it aside before fetching.')
 part=p.with_name(p.name+'.incomplete')
 for url in urls(r):
  result=sp.run(['curl','--proto','=https','--proto-redir','=https','--connect-timeout','15','--max-filesize',r['bytes'],'-fsSL',url,'-o',str(part)])
  if not result.returncode and good(part,r):part.replace(p);return
  part.unlink(missing_ok=True)
 raise RuntimeError('Could not retrieve '+k)
def lock():
 data=rows('source-files.tsv')
 src={key(r)for r in rows('source-versions.tsv')}
 binary=rows('debian.tsv')
 require(len(binary)==719 and {(r['source'],r['source_version'])for r in binary} | {('libime','1.1.10+dict20250327-1'),('fcitx5','5.1.12-2')}==src,'binary versions')
 require(len(src)==428 and {key(r)for r in data}==src,'source versions')
 require(len(data)==len(set(map(path,data)))==1378 and sum(int(r['bytes']) for r in data)==3272766992,'file count')
 for r in data:
  require(re.fullmatch(r'(trixie|security)/pool/(updates/)?main/[A-Za-z0-9+~_.\-/]+',path(r)) and '..' not in P(path(r)).parts and re.fullmatch('[0-9a-f]{64}',r['sha256']),str(r))
 records={r['file']:r for r in rows('verified-downloads.tsv')}
 require(set(records)==set(map(path,data)),'download record mismatch')
 for r in data:
  v=records[path(r)]
  require((v['sha256'],v['bytes'])==(r['sha256'],r['bytes']),path(r))
  r['verified_url']=v['verified_url']
  list(urls(r))
 return data
def audit(data):
 groups=collections.defaultdict(list)
 for r in data:
  p=D/path(r);require(good(p,r),str(p));groups[key(r)].append(r)
 ds=[]
 for (src,ver),group in sorted(groups.items()):
  dsc,=[r for r in group if path(r).endswith('.dsc')]
  p=D/path(dsc)
  s=p.read_bytes().decode('utf-8',errors='replace').replace('\r\n','\n')
  require(re.search('^Source: (.+)$',s,re.M)[1]==src and re.search('^Version: (.+)$',s,re.M)[1]==ver,str(p))
  fields=re.search(r'^Checksums-Sha256:\n((?:[ \t]+[^\n]+\n)+)',s+'\n',re.M)
  require(fields is not None,'missing SHA256 '+src)
  members=[tuple(line.split()) for line in fields[1].splitlines()]
  signed=[(r['sha256'],r['bytes'],P(r['path']).name)for r in group if r!=dsc]
  require(sorted(members)==sorted(signed) and len(signed)>0 and all((D/path(r)).parent==p.parent for r in group),'dsc mismatch '+str(p))
  ds.append((src,ver,path(dsc),str(len(signed)),str(sum(int(r['bytes'])for r in group))))
 return ds
if __name__=='__main__':
 args=sys.argv[1:]
 download=args[:1]==['--fetch']
 if download:args=args[1:]
 data=lock()
 if args:
  require(len(args)==2,'sources.py [--fetch] [SOURCE EXACT_VERSION]')
  data=[r for r in data if key(r)==tuple(args)]
  require(bool(data),'no such locked version')
 if download:
  with cf.ThreadPoolExecutor(4) as pool:list(pool.map(fetch,data))
 ds=audit(data)
 print('OK',len(ds),'source versions,',len(data),'files,',sum(int(t[4])for t in ds),'bytes')
