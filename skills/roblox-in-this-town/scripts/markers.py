import subprocess, numpy as np, sys, json
v = sys.argv[1]
cmd=['ffmpeg','-v','error','-i',v,'-vf','scale=32:18','-f','rawvideo','-pix_fmt','rgb24','-']
raw=subprocess.run(cmd,capture_output=True).stdout
a=np.frombuffer(raw,np.uint8).reshape(-1,18,32,3).astype(int)
m=a.mean(axis=(1,2))
mag=[(x[0]>180 and x[2]>180 and x[1]<90) for x in m]
runs=[]; i=0
while i<len(mag):
    if mag[i]:
        j=i
        while j<len(mag) and mag[j]: j+=1
        runs.append((i,j)); i=j
    else: i+=1
print(json.dumps({"frames":len(mag),"runs":runs}))
