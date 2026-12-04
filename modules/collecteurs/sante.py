import sys,json,subprocess,os
d=sys.argv[1]
lg=sys.argv[2] if len(sys.argv)>2 and sys.argv[2] in ("fr","en","de","es") else "fr"
base=os.path.join(os.path.dirname(os.path.abspath(__file__)),"..","i18n","langues")
def _charge(l):
    try:
        with open(os.path.join(base,l+".json"),encoding="utf-8") as f: return json.load(f)
    except Exception: return {}
_fr=_charge("fr"); _lg=_charge(lg)
def tr(cle,**kw):
    txt=_lg.get(cle) or _fr.get(cle) or cle
    for k,v in kw.items(): txt=txt.replace("{"+k+"}",str(v))
    return txt
try: j=json.loads(subprocess.run(["sudo","-n","smartctl","-j","-a","/dev/"+d],capture_output=True,text=True).stdout or "{}")
except Exception: j={}
if "smart_status" not in j: sys.exit(3)
niv=0; L=[]
def up(n):
    global niv; niv=max(niv,n)
if j["smart_status"].get("passed"):
    L.append(tr("sante.ok"))
else:
    up(2); L.append(tr("sante.bad"))
t=j.get("temperature",{}).get("current")
if t is not None:
    if t<50: s=tr("sante.t_ok")
    elif t<60: s=tr("sante.t_warm"); up(1)
    else: s=tr("sante.t_hot"); up(1)
    L.append(tr("sante.temp",t=t,s=s))
h=j.get("power_on_time",{}).get("hours")
if h is not None:
    yr_str = ("%.1f"%(h/8760)).replace(".", ",") if lg in ("fr", "de", "es") else "%.1f"%(h/8760)
    L.append(tr("sante.hours",h=h,days=h//24,years=yr_str))
n=j.get("nvme_smart_health_information_log")
if n:
    pu=n.get("percentage_used")
    if pu is not None:
        if pu>=90: up(2)
        elif pu>=70: up(1)
        L.append(tr("sante.wear",pu=pu,left=max(0,100-pu)))
    sp=n.get("available_spare")
    if sp is not None:
        if sp<20: up(2)
        L.append(tr("sante.spare",sp=sp))
    me=n.get("media_errors",0)
    if me>0: up(2)
    L.append(tr("sante.media",me=me,why=(tr("sante.media_bad") if me>0 else tr("sante.media_ok"))))
    if n.get("critical_warning",0)>0: up(2); L.append(tr("sante.crit"))
else:
    a={x["id"]:x for x in j.get("ata_smart_attributes",{}).get("table",[])}
    for i in (231,233,177):
        if i in a:
            v=a[i]["value"]
            if v<=10: up(2)
            elif v<=30: up(1)
            L.append(tr("sante.atawear",v=v))
            break
    for i,lv in ((5,1),(197,1),(198,2)):
        if i in a:
            r=a[i]["raw"]["value"]
            if r>0: up(lv)
            L.append(tr("sante.sec",nom=tr("sante.n%d"%i),r=r,why=(tr("sante.e%d"%i) if r>0 else tr("sante.sec_ok"))))
print("\n".join(L)); sys.exit(niv)
