from pathlib import Path
import subprocess, json, sys
root=Path(__file__).resolve().parent.parent
exe=Path(sys.argv[1]).resolve()
out=root/'cad'/'stl'
out.mkdir(parents=True,exist_ok=True)
parts=['housing','lid','carrier_left','carrier_center','carrier_right','grip_front','grip_back']
results=[]
for part in parts:
    target=out/('StrideGuard_v1_'+part+'.stl')
    p=subprocess.run([str(exe),'-o',str(target),'-D','part="'+part+'"', 'StrideGuard_v1.scad'],cwd=root,capture_output=True,text=True,timeout=240)
    log=p.stdout+p.stderr
    ok=p.returncode==0 and target.exists() and target.stat().st_size>84 and 'ERROR:' not in log and 'WARNING:' not in log and 'Simple:       no' not in log
    print(part, 'PASS' if ok else 'CHECK', p.returncode, flush=True)
    results.append({'part':part,'pass':ok,'returncode':p.returncode,'log':log})
(root/'tests'/'cad_render_results.json').write_text(json.dumps(results,indent=2),encoding='utf-8')
sys.exit(0 if all(x['pass'] for x in results) else 1)

