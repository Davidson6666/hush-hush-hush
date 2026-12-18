# usage: split.py video.mp4 firstShotId [count]
import subprocess, sys, json, os
v=sys.argv[1]; ids=[int(x) for x in sys.argv[2].split(',')]; count=len(ids)
here=os.path.dirname(os.path.abspath(__file__)); proj=os.path.dirname(here)
r=json.loads(subprocess.run(['python3',os.path.join(here,'markers.py'),v],capture_output=True,text=True).stdout)
runs=r['runs']
out=os.path.join(proj,'planos'); os.makedirs(out,exist_ok=True)
fps=30.0
done=[]
for k in range(min(len(runs)-1,count)):
    a=runs[k][1]; b=runs[k+1][0]
    sid=ids[k]
    dst=os.path.join(out,'plano%02d.mp4'%sid)
    vf=("select='between(n\\,%d\\,%d)',setpts=N/30/TB,transpose=2,crop=738:1312,scale=1080:1920:flags=lanczos,setsar=1"%(a,b-1))
    subprocess.run(['ffmpeg','-v','error','-y','-i',v,'-vf',vf,'-an','-r','30','-c:v','libx264','-preset','veryfast','-crf','16','-pix_fmt','yuv420p',dst],check=True)
    done.append((sid,(b-a)/fps))
print(done)
