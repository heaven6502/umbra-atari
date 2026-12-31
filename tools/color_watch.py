"""color_watch.py title|dock - looks at every frame around the screen changes: colour where it does not belong, planet or logo without colour"""
import sys
from run import *; import play as P
from PIL import ImageChops
S=U + 'build/'
grey=lambda c: max(c)-min(c)<12
bad={}; n=0; last=None
def note(w,i,im):
    bad.setdefault(w,[]).append(i)
    if len(bad[w])==1: im.save(S+'bad_%s.png'%w.replace(' ','_'))
def cols(im,b): return im.crop(b).getcolors(99999)
def look(a,k,what,kind):
    global n,last
    for i in range(k):
        a.frame(1); im=shot(a); n+=1
        if kind=='logo':
            if any(grey(c) and max(c)>40 for m,c in cols(im,(40,153,296,200))): note(what+' grey logo',i,im)
            boxes=[(0,0,336,153),(0,201,336,240)]
        elif kind=='dock':                      # all colour lies on one of the two discs
            boxes=[(0,153,336,240)]; px=im.load()
            q=[(x,y) for y in range(0,152,2) for x in range(0,336,2) if not grey(px[x,y])]
            if not q: note(what+' planet without colour',i,im)
            elif not any(all((x-cx)**2+(y-cy)**2<(r+3)**2 for x,y in q) for cx,cy,r in ((225,68,44),(168,88,46))): note(what+' colour off the planet',i,im)
        else: boxes=[(0,0,336,152),(0,217,336,240)]
        for b in boxes:
            if any(not grey(c) for m,c in cols(im,b)): note(what+' colour outside',i,im); break
        if kind=='dock':
            v=im.crop((100,0,296,152)); hue={c for m,c in v.getcolors(99999) if not grey(c)}
            lit=v.convert('L').point(lambda x:255 if x>110 else 0)
            if last:
                h=hue!=last[0]; p=lit.crop((60,20,120,100)).tobytes()!=last[1].crop((60,20,120,100)).tobytes()
                if h and not p: note(what+' hue without picture',i,im)
            last=(hue,lit)
which=sys.argv[1]
with connect() as a:
    P.play(a,['boot'])
    if which=='title':
        look(a,150,'title','logo'); a.joy(0,'centre',True); look(a,60,'start','none'); a.joy(0,'centre',False)
        P.play(a,['250']); a.poke(LAB['leave'],LAB['LV_DEAD']); P.play(a,['200']); look(a,200,'over','none')
    else:
        P.play(a,'fire 10 none 250'.split()); a.poke(LAB['leave'],LAB['LV_DOCK']); 
        while not a.peek(LAB['planet_next'])[0]: a.frame(1)
        look(a,60,'arrive','dock')
        P.play(a,'down 5 none 25 down 5 none 25 down 5 none 25'.split())
        def press(d,k,w):
            a.joy(0,'centre' if d=='fire' else d,d=='fire'); look(a,8,w,'dock'); a.joy(0,'centre',False); look(a,k,w,'dock')
        press('fire',30,'to map')
        for i in range(6): press('down',18,'choose')
        press('fire',30,'back'); [press('up',22,'up') for i in range(4) if a.peek(LAB['sel'])[0]]
        shot(a).save(S+'before_launch.png')
        a.joy(0,'centre',True); a.frame(20); a.joy(0,'centre',False); look(a,60,'launch','none')
print(which,'frames',n,'bad',{k:(len(v),v[:6]) for k,v in bad.items()})
