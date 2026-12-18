# sheet.sh out.png id1 id2 ...  -> one frame at 60% of each plano, 4 per row
cd "$(dirname "$0")/.."
out=$1; shift
tmp=work/tmp_$(basename $out .png)_$$; mkdir -p $tmp
i=0
for id in "$@"; do
  f=planos/plano$(printf %02d $id).mp4
  d=$(ffprobe -v error -show_entries format=duration -of csv=p=0 $f)
  t=$(python3 -c "print($d*0.6)")
  ffmpeg -v error -y -ss $t -i $f -frames:v 1 -vf "scale=270:480,drawtext=text='$id':x=8:y=8:fontsize=36:fontcolor=yellow:borderw=3" $tmp/$(printf %03d $i).png
  i=$((i+1))
done
n=$i; cols=4; rows=$(( (n+cols-1)/cols ))
ffmpeg -v error -y -framerate 1 -i $tmp/%03d.png -vf "tile=${cols}x${rows}" -frames:v 1 $out
