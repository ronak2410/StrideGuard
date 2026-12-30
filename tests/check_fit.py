from pathlib import Path
import subprocess,sys,tempfile,json
root=Path(__file__).resolve().parent.parent
exe=Path(sys.argv[1]).resolve()
checks=['control','housing_core','shaft_core','grip_core','housing_shaft','housing_grip','core_pairs','grip_motor_sos','carrier_sensors']
results=[]
with tempfile.TemporaryDirectory() as td:
    for name in checks:
        out=Path(td)/(name+'.stl')
        p=subprocess.run([str(exe),'-o',str(out),'-D','part="none"','-D','check="'+name+'"',str(root/'tests'/'fitcheck.scad')],capture_output=True,text=True,timeout=120)
        log=p.stdout+p.stderr
        empty='Current top level object is empty' in log and not out.exists()
        solid=p.returncode==0 and out.exists() and out.stat().st_size>84
        ok=solid if name=='control' else empty
        print(name, 'PASS' if ok else 'CHECK',flush=True)
        results.append({'check':name,'pass':ok,'empty':empty,'solid':solid,'returncode':p.returncode,'log':log})
(root/'tests'/'fit_results.json').write_text(json.dumps(results,indent=2),encoding='utf-8')
sys.exit(0 if all(r['pass'] for r in results) else 1)

