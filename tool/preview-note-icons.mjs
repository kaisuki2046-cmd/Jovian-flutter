import { readFileSync } from 'node:fs';

// Reuse the four Flutter paths and existing card gestures in the 12/13 build.
export function colorNoteIcons(update) {
  const deck = readFileSync(new URL(
    '../src/features/destiny/view/destiny_note_deck.dart', import.meta.url,
  ), 'utf8');
  const source = deck.split('class _FortuneTopicGlyph extends CustomPainter {')[1];
  const height = Number(deck.match(/_jumpHeight = ([\d.]+);/)?.[1]);
  const duration = Number(deck.match(/_jumpDuration = Duration\(milliseconds: (\d+)\)/)?.[1]);
  if (!height || !duration) throw Error('无法读取运势图标跳动参数');
  const palette = Object.fromEntries(
    Array.from(source.matchAll(/static const _(\w+) = Color\((0x[\da-f]{8})\);/gi),
      ([, name, value]) => [name, Number(value)]),
  );
  const ink = name => {
    if (!Object.hasOwn(palette, name)) throw Error('缺少运势图标颜色 ' + name);
    return 'A.bl(' + palette[name] + ')';
  };
  const muted = (name, role) =>
    '(this.note.active?' + ink(name) + ':this.note.dark?' +
    ink('night' + role) + ':' + ink('grey' + role) + ')';
  const fill = name => {
    const role = ['sky', 'paletteWhite', 'gold', 'pink'].includes(name) ? 'Fill'
      : name === 'cream' ? 'Light' : name === 'blue' ? 'Edge' : 'Detail';
    return 'p.r=' + muted(name, role) + '.gq()\n';
  };
  const circle = (x, y, radius, name) =>
    fill(name) + 'a.c3(new A.k(' + x + ',' + y + '),' + radius + ',p)\n';
  const edge = ['blue', 'paletteEdge', 'bronze', 'rose'].map(ink);
  // A new key restarts only the selected glyph. A cancelled drag has no new
  // destination, and the timer changes colour without playing a user gesture.
  update('a91', [
    ['q.w=0\nq.x=null', 'q.w=0\nq.x=null\nq.noteJump=0'],
    ['if(a===r.x)return', [
      'if(a===(r.x??r.w)&&r.a.e&&!r.z){',
      'r.noteJump=(r.noteJump||0)+1',
      'r.B(new A.bHI(r,r.x))}',
      'if(a===r.x)return',
    ].join('\n')],
    ['bei(a,b){', 'bei(a,b,automatic=false){'],
    ['if(n.x!==l)n.B(new A.bHI(n,l))', [
      'if(n.x!==l){',
      'if(automatic)n.noteJump=0',
      'else if(l!==(n.x??n.w))n.noteJump=(n.noteJump||0)+1',
      'n.B(new A.bHI(n,l))}',
    ].join('\n')],
    ['new A.aCG(p,o.gbdq(),n)',
      'Object.assign(new A.aCG(p,o.gbdq(),n),{jumpId:q&&!o.y?(o.noteJump||0):0})'],
  ]);
  update('bHK', [['if(s.gagP())s.I8(1)', 'if(s.gagP())s.bei(1,null,true)']]);
  update('aCG', [
    ['s=j.rx\nq=(s==null?j.k3:s).a6(0.76)',
      'q=h?[' + edge + '][c.a]:i?' + ink('nightEdge') + ':' + ink('greyEdge')],
    ['new A.bvg(c,q,r)', 'new A.bvg(c,q,{active:h,dark:i,jump:this.jumpId})'],
  ]);
  // The inner builder uses the engine's TweenAnimationBuilder, easeInOut
  // and Transform.translate. Keep the original 17/24 size animation outside.
  update('bvg', [
    ['s=this.a\nr=17+7*b', 's=this.a\nif(s==null)return A.zM(c,null,new A.k(0,-' +
      height + '*4*b*(1-b)))\nr=17+7*b'],
    ['q=A.a8(this.b,this.c,b)\nq.toString\nreturn A.cR', 'q=this.b\nconst glyph=A.cR'],
    ['new A.a7h(s,q,null),new A.P(r,r),!1)', [
      'Object.assign(new A.a7h(s,q,null),{note:this.c}),new A.P(r,r),!1)',
      'if(!this.c.active||!this.c.jump)return glyph',
      'const jump=A.SF(new A.bvg(null,null,null),glyph,B.df,new A.aY(' +
        duration * 1000 + '),new A.b9(0,1,t.H7),t.i)',
      'jump.a=new A.aq("note-jump-"+this.c.jump,t.O)',
      'return jump',
    ].join('\n')],
  ]);
  update('a7h', [
    ['case 0:a.c3(B.lh,9,r)', 'case 0:' + fill('sky') + 'a.c3(B.lh,9,p)\na.c3(B.lh,9,r)'],
    ['16.2,7.8', '16.9,7.1'], ['13.9,13.9', '14.1,14.1'],
    ['7.8,16.2', '7.1,16.9'], ['10.1,10.1', '9.9,9.9'],
    ['a.bD(o,r)', fill('blue') + 'a.bD(o,p)\n' + fill('coral') +
      'o=A.ji()\no.iZ(16.9,7.1)\no.f2(14.1,14.1)\no.f2(9.9,9.9)\no.bH()\na.bD(o,p)\n' +
      circle(12, 12, 1, 'cream')],
    ['a.bD(n,r)', fill('paletteWhite') + 'a.bD(n,p)\na.bD(n,r)'],
    ['a.c3(B.b5P,1.1,p)', circle(7, 12.2, 1.7, 'violet')],
    ['a.c3(B.b7e,1.1,p)', circle(10, 7.7, 1.7, 'coral')],
    ['a.c3(B.b6Z,1.1,p)', circle(15.6, 8.2, 1.7, 'amber')],
    ['case 2:a.c3(B.lh,8.65,r)', 'case 2:' + fill('gold') + 'a.c3(B.lh,8.65,p)\na.c3(B.lh,8.65,r)'],
    ['a.ep(A.ld(A.f0(B.lh,5.6,5.6),B.b9C),r)', fill('cream') +
      'o=A.ld(A.f0(B.lh,5.6,5.6),B.b9C)\na.ep(o,p)\na.ep(o,r)'],
    ['A.c9x(s,1.2)', 'A.c9x(' + muted('cream', 'Light') + ',1.4)'],
    ['for(l=0;l<5;++l){a.bD(m,r)', circle(0, 0, 5.2, 'pink') + 'for(l=0;l<5;++l){a.bD(m,p)\na.bD(m,r)'],
    ['a.c3(B.o,1.25,p)', circle(0, 0, 2.5, 'cream') + circle(0, 0, 1.6, 'amber')],
  ]);
}
