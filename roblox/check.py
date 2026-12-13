import re,sys,glob
lib=open('lib/client_head.lua').read()
libn=set(re.findall(r'^local (?:function )?([A-Za-z_][\w, ]*)',lib,re.M))
names=set()
for n in libn: names|={x.strip() for x in n.split(',')}
for f in glob.glob('ep/*_client.lua'):
    s=open(f).read()
    mine=set()
    for n in re.findall(r'^local (?:function )?([A-Za-z_][\w, ]*)',s,re.M): mine|={x.strip() for x in n.split(',')}
    bad=mine&names
    if bad: print(f,'SHADOW',bad)
print('check done')
