# the whole quick preview: bash prev.sh <seconds>
mkdir -p pv3; rm -f pv3/*; seq 0 4 $(($1-1)) | xargs -P4 -I{} sh -c 'b=$(({}+4)); [ $b -gt '$1' ] && b='$1'; node prev.cjs {} $b pv3/$(printf %03d {}).mp4'
for f in pv3/*.mp4; do echo "file '$f'"; done > pv3.txt
ffmpeg -loglevel error -y -f concat -i pv3.txt -i score.wav -c:v copy -c:a aac -b:a 160k -t $1 astute-anteprima.mp4 && echo ok
