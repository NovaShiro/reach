import subprocess
import sys,os;S=sys.argv[1]+'/';A=os.getcwd()+'/assets/audio/' # run from the project folder with the folder tests/trailer.sh recorded into
# scene, from, to, punch-in, fade in, fade out
C=[('open',0,6.4,0,.6,.5),('gods',0,12.55,0,0,.15),('toma',.35,3.25,1,0,0),('ryusen',.35,3.2,1,0,0),('homurei',.35,3.4,1,0,0),('ikazu',.35,3.2,1,0,.3),
('town',.1,2.7,0,.25,.25),('pages',0,12.7,0,.2,.3),('life',0,.9,0,.25,0),('life',1.75,7.3,0,0,.3),('yumekaze',.35,3.2,1,0,0),('kanenari',.35,3.2,1,0,0),('hagane',.35,4.6,1,0,.35),('end',0,5.15,0,.3,.6)]
inp=[];f=[];t=0;P={}
for i,(s,a,b,z,fi,fo) in enumerate(C):
    inp+=['-ss',str(a),'-t',str(b-a),'-i',S+s+'.avi'];d=b-a;P[i]=t
    v=f'[{i}:v]fps=30,'+('crop=1408:634:96:40,scale=1600:720:flags=lanczos,' if z else '')+'setsar=1'
    if fi: v+=f',fade=t=in:st=0:d={fi}'
    if fo: v+=f',fade=t=out:st={d-fo}:d={fo}'
    f.append(v+f',format=yuv420p[v{i}]')
    f.append(f'[{i}:a]aresample=48000,aformat=channel_layouts=stereo,apad,atrim=0:{d},afade=t=in:d=0.03,afade=t=out:st={d-.08}:d=0.08[a{i}]');t+=d
n=len(C);g=P[1];e=P[n-1]
inp+=['-i',A+'music_title.ogg','-stream_loop','3','-i',A+'music_boss.ogg']
f.append(''.join(f'[v{i}][a{i}]' for i in range(n))+f'concat=n={n}:v=1:a=1[v][fx]')
f.append(f'[{n}:a]aresample=48000,aformat=channel_layouts=stereo,atrim=0:{g+.3},afade=t=in:d=1,afade=t=out:st={g-.4}:d=0.7,volume=0.8[m1]')
f.append(f'[{n+1}:a]aresample=48000,aformat=channel_layouts=stereo,atrim=0:{e-g+1.2},afade=t=out:st={e-g-.2}:d=1.4,volume=0.62,adelay={int(g*1000)}:all=1[m2]')
f.append('[fx]volume=1.0[fx1];[fx1][m1][m2]amix=inputs=3:duration=first:normalize=0,loudnorm=I=-15:TP=-1.5:LRA=11,aresample=48000[a]')
print('length',t,P)
subprocess.run(['ffmpeg','-v','error','-y']+inp+['-filter_complex',';'.join(f),'-map','[v]','-map','[a]','-c:v','libx264','-preset','slow','-crf','19','-pix_fmt','yuv420p','-c:a','aac','-b:a','160k','-movflags','+faststart','build/Bellwarden-trailer.mp4'],check=True)
