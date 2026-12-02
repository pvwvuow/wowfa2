-- tests of the options window in Persian (Modules/Options.lua, Locale_Options.lua, Locale_Options2.lua).
-- Run by tests/run.lua: loadfile(...)(check, F).
-- WANT holds a 4-letter fingerprint of every text the owner's client wrote down with /wowfa dump ui
-- (2 Dec, 1247 texts; "a/b" = the text, and the same text with its numbers as #). It tells two things:
-- a row whose English is not one of those texts (a typo: it could never match), and how many exported
-- texts have no row yet. Both are printed and neither fails the build (texts of other addons, device
-- names and spoken sample phrases stay English on purpose).
local check, F = ...
local O = F.OptUI
local FAP = "[" .. string.char(216) .. "-" .. string.char(219) .. "]"
local function isfa(s)
    return type(s) == "string" and string.find(s, FAP) ~= nil
end

check("optui: the rows of the options window are loaded", O.Rows() > 600, tostring(O.Rows()))
check("optui: a setting name has its Persian", isfa(O.Find("Lock Action Bars")))
check("optui: letter case, spaces and colour codes do not matter", isfa(O.Find("|cff808080not   bound|r")))
local u = O.Find("Under 30%")
check("optui: a number is a value (Under 30%)", isfa(u) and string.find(u, "30", 1, true) ~= nil, tostring(u))
local b = O.Find("Toggle Bag 3")
check("optui: a numbered key binding (Toggle Bag 3)", isfa(b) and string.find(b, "3", 1, true) ~= nil, tostring(b))
check("optui: a text with no row stays English", O.Find("Zzz no such setting") == nil)
check("optui: another window never gets these rows", F.GameUIExtra("Lock Action Bars", "MailFrame") == nil)
local tip = O.Tip("|cffffffffOpen Mic|r: Allows for the transmission of voice chat by just speaking.")
check("optui: a tooltip line Choice: description is put together", isfa(tip), tostring(tip))
check("optui: a setting description has its Persian",
    isfa(O.Find("Automatically exit Away mode" .. string.char(10) .. "upon moving or talking.")))
for k, v in pairs((O.Keys())) do
    if string.find(v, "~", 1, true) or string.find(k, "  ", 1, true) then
        check("optui: a row is clean: " .. k, false)
    end
end

local WANT = [[
01te 02ep 02se 02x2 03fz/f4wa 03gk 046d 04c6 04hu 06cy 0799 07ij 07p3 07r2 082r 0a5c 0caw 0ccn 0dzw 0fxe 0h0t 0jy4/8b1m 0k9c/2a3l 0obv 0pr6 0q05 0qa3
0qcp 0r0j 0r53 0sa3 0tcy/ys7l 0ucb 0ufe 0xe6 0xq0 13lg 1585 16h1 187w 18ad/v8cj 1afg 1awx 1b0l 1b36 1b9a 1cvm 1cxr 1edl 1ggg 1igr 1ilu 1jne 1jwx 1kvp
1mjn 1mmh 1new 1rk4 1s78 1smx 1ur3 1v4l 1xp0/1xol 1xty 1yc5 1yzy 1zbr 1zi2 2082 228o 23mh 24nk 24rp 253z 25bm 25t4 27lx 27tr/nxyy 27xp 296y 29fs 29lh
2b3o 2ck0 2fad/wk6h 2g7r 2gl1 2hld 2i6w 2kjq 2mxm 2njb 2ow1 2oxt 2qka 2qza 2s0i 2slh 2sm9 2sym 2tzw 2uxe 2vpm 2wns 2xu4 2y7y 2yeh 2yx1 2zyh 3039 30sr
32cb 33us 33wr 34w5 384i 38ga 38h1/2sn2 39o4 3a9c 3abe 3azh 3c9q 3chk 3cy1 3g4q 3h2m 3job 3jty 3moh 3of9 3p6s 3qdo 3r80 3t55 3tb1 3tji 3u5h 3uac 3va1
3yod/5upj 40yz 41pp 42w5 43ex 44tg 44vs 45er 4613 47jd 48iu 4bpc/l3t5 4c16 4des 4f1i 4f7b 4j37 4jt6 4mnh 4my9 4n3n 4nnb 4o97 4okd 4p0k 4p9m 4q7o 4q9p
4spx 4ucn 4v5o 4vkj 4y1k 4ylb 4znd 50de 528a 52f5 5339 534s 53f3 54c6 55ke 56np 56vf 56zj 576m 59ak 5a4k 5b58 5bor 5flu 5gcd 5gzq 5h2s 5i6u 5jec/5jdy
5jed/5jdy 5jee/5jdy 5jef/5jdy 5jlh 5l2n 5maf 5pag 5rxp 5v1l 5w9m 5ww4 5x4y 5yds 5ylj 60tt 6124 619q 63dl 63rr 64vd 65u2 65uj 66fl 66u4 67rj 68td 68w7
68zt 6bp9 6cch 6fa4 6fdb 6fmd 6g7i 6gp1 6j73 6jmz 6jz5 6m3v 6mu9 6q2q 6qmh 6qtb 6qvf 6ray/ptuz 6rrp 6szd 6tqg 6vkm 6xog/07pk 6y9n/7i42 6yf5/07pk
6z5u/07pk 6zni 6zqm 6zwj/07pk 707n 70n8/07pk 70nm 71dg 71dx/07pk 724m/07pk 728o 72uy 72vb/07pk 73m0/07pk 74jc 76bf 76id 77e2/te98 78kc 7bgl 7evr 7gvz
7h9u 7jdp 7ju0 7lsh/v8cj 7mqn 7okc/y8oz 7pll 7r9x 7sfc 7vaa 7vhq 7vsn 817s 81ju 84h2 84uk 87mp 883f 8axf 8bl0 8fbi/8fb3 8fbj/8fb3 8fbk/8fb3 8fbl/8fb3
8fbm/8fb3 8fbn/8fb3 8fbo/8fb3 8hs1 8j4f/j3gu 8jcj 8jdr 8kex 8lit 8m7i 8m7j/x7ei 8r2h 8sk6 8ssl 8tdn 8u85 8vja 8wdx 8z18 90ef 90kq 93di 956k 95yq 9813
9ale 9aqi 9biz 9d03 9duf 9fl6 9g6a 9hwy 9j0z/9j0l 9j10/9j0l 9j11/9j0l 9j12/9j0l 9krb 9l9a 9lmg 9n2s 9njj 9nvk 9qdx/mda0 9r4m/mda0 9rvb/mda0 9sm0/mda0
9sru 9tcp/mda0 9u0p/ybwy 9ulm 9vim 9vli 9wjk 9xbj 9z64 9zkb a1dh a1x1 a3md a4n5 a8je abjl adlk aeef aemy aglv aji8 ak3l aklw aljr ambc amcg anqv anrm
aor0 ap10 aqdv aqm3 areo at0t au7g auha avd8 awit axeg ay7p aydi aykk ayrj azzz b39t b775 b8vs b8y7 b95t b991 ba36 bbix bbp6 bcr9 bg88 bgrk bka6/6d1d
bl8w bloy bmde bnih boxx bpk2 br7r bt68/dj0h bvyl bwlw/o6m4 bxcd by7o bykw bz4p bzbt c1gd c2ms c68l c7hy c7q9 c8ea c8ug c9c4 cc9a cdvy cez9 ch41 cj95
cka7 ckhf cm75/6o7d co9y cpno cq01 crz4 cslt/ci7q ct9j ctyr cu14 cw8q cywd d03o d49z d4j9 d4rl d5bc d62d d6i4/sj71 d6pf d6px d75k d8qt d912 damm de8l
dedm deix dfkw dg4o dhml dix6 djfv dju2 dk1d dk5v dlaq dmip do92 dowh dpw0 dsyh dt4f dt6j du5c dvaz dvrh dvvh dw7c dy4w dyte dz5e dzal/v8cj dzge dzmo
e1e7 e3qp e3vp e3w1 e7ls e7ma e8li e9mr eaxw eaxx/eaxk ebsx edc9 ehvh ej1n ek9b ekiv elv8 emfe emsb enir eo6y er3f er7g et4d/f6ou eu9p euvk ewdm ey0f
eye9 f000/ezzl f156 f30m f39m f54f f5uo f7hz f7tv f8x6 fbu1 fc9c fcqf feds fgcu fgmy fgx4 fhni fhxu fmow fn59/05nq fo40 fony fps1 fqgn fs6z fs9v fsko
ftwy fu0k fu6n fvxo fyai g18g g2ey g2q7 g5cd g5q6 g5u0 g6bz g763 g8ot gax0 gcdi gfcr gfz6 ggqu ggri ghcr ghsz gior gj1x gjwt gk8t gkbi gkfm gkfx gksg
gkxf gm9f/6dar goqb gpya gq0y gqmq gqxp grj0 gtpf gufk gvx3/j3gu gyfw h01j h0f4 h280 h3pd h49z/4njl h5yz h666 h81b hajp harx hb6x hb9p hcr0 heo2 hfon
hfu6 hh88 hhfl hhvl him8 hn2n hn2x hpuv hr0b hr32 htme huv2 hw3a hyp8 i1kf i3kg i89n i9ia ib3d idjz idme idzv ievf ifcy ifss ihhp ij36 ikig imgs imzu
iq0g iqqw iqss iqun isqa it68 iuif iv6k ivt3 ixst iy0e izx5 j0sl j3el j6gd j6ky j744 j7kv j8qd/40u9 jal4 jap0 japy jb52 jc38 jdbg je5k je87/uwic jeff
jf4z jftt/r5ed jfwa jgzj jhna jhow ji50 jihj jj05 jkjp jko7 jl8n jmkv jo62 jpq0 jqbg jsr5 jvwh jxdr jxzm jyb8 jz59 jz7v k0jy k3qt k6ep k77p k7dz k7pd
k7u7 k8wn kb8g kce9 kcep kcs6 kdb7 kdld kdy4 kgxg kidq kjbf klz6 kmzp koc1 kqjc kqrk ktus kv76 ky6a l02c l0h4 l137 l1b6 l2nc l42a/fwth l4q7/7i42 l6sz
l6y2 l71n l7a2 l825 l8qs l9eb l9ts l9xu lbh4/p0fa lbm8 lc5r lg9x lhcn lifd ljkv lm1p ln0z ln57 look lr0p lr76/7c66 lrbs ls08 lsbd lsnq lsrl lt8j lu5j
lumf/dj0h luqc lv32 lvgs lxme lypt m05d m2rs m4yt m64i m6v3 m7mh m8x4 m9gq m9p0 mcx6 mdhw mdn3 mdzf mebc mee3 merg/bryi mfdt mgfk mho8 mhzc micw miny
mjk4 mnk6 moqe mowv mvdc mvod mvv6 mypa mzix n00b n0tg n234 n27q n2lz n32j n4c7 n4cd n622 n6lh n6mz n80t naef nafs najh nb32 ndrn ne37 neh1/z9zm
neq6/a3cn nf88 nfds nfp2 nfus nfv0 ng6y ngd5 nhnl ni23 njq0 nl07 nle1 nmv4 nnls no19 no7j noh9 nqd9 nqf1 nrm4 nsgn nta4 nund nv7n nwq8 nwvb nxqv ny9v
nyaj nysr nzeq o0kj/1xol o1lj o1p8 o211 o33o o3rp o3zl o64g o758 o78r o9kb obqd ocuq oe7o oe7p ofjv oflg og84/ymve ogtb ohls oidi oktx onm3 opdj oqlg
oqt5 orjf ovd2 oxc5 p0q2 p0yo p109 p18o p19m p2uy p7xk p9tf pb7w pbih pcpv/cza4 pd5p pf12 pglj pgpw pj3r pky1 pkyx plbz po1g pr20 ps4q puz1 pvj7 pwo0
pws2 pzug q030 q0am q1q6 q3s6 q46o q4hh q54p q69l qa1b qaui qc62 qefw qeuh qfqy qg2f qhf2 qhq0/5cdq qhum qjbu qjjz qjls qjqs qjsc qkm9 qlgh qm7f qnqn
qosq qp10 qpd7 qpqo qqpa qqvd qr07 qv28 qv2x qvnq qx65 qxi2 qya6 qydk/j3gu qz9r r07c r0m3 r0x9 r1cz r2i9 r2ki r54e r8ux r8w9 rd6s rdnp rfa9 rg45
rh1l/7i42 riga rilg riln rilr rilu rje2 rjhw rlsl ro1d rpph rpyb rr9p rtkm ry29 rys4 s069 s1t8 s1wr s2ly s45z s4e2 s4yj s57n s5k6 s71s s763 s99y s9gx
s9nx sacz sb6x sb9v sdmj sdp3 seut/klbh sgaw sgbq sgq3/sse7 sgq4/sse7 sgq5/sse7 sgsm siw0 sjie sjk8 sjul sk5i skbk smgc snl4 snzn sq8o sqmy srlk
ssel/sse7 ssem/sse7 ssen/sse7 sseo/sse7 ssep/sse7 sseq/sse7 sser/sse7 sses/sse7 sset/sse7 ssft sstz suz5 syob sz3z t154 t1p9 t27u t39p t3o9 t41l t4el
t562 t5vl t8pv t98f tb78 tcqm tfg5/tffo tgvt tgvx thbh thx6 tidi tji6 tjkl tk28 tkqk tm81/bf8m tmo3 tnc9 tpl7 try6 ts2g tszc tttl tug6 tuor/j3gu twxe
tx03 tx6z txb8 tyf0 tzmr tzs4 u1hd/3icv u2ci/howr u2gm u2kf u72o u7oq u7vb u8ic udji udqu ue2m ufke ufvd uglt ugmt uh4m ujyu uk0p uk97 ul93 unig upmc
usi0 uueh uukr uww8 ux1t uxoh uy1t uzac uzfo v0qi v2rv v34t v3e0 v4k0 v4ro v5r6 v6vg vaja vbdn vcas vcdu vd30 vebk vej5 vf6p vg2n vipx vok4 vp0f
vp99/6dar vps2 vq7z/cza4 vrsq vtn1 vv3i/bec2 vvtl vweo vxui vzph w271 w2bx w2cz w2tu w4ph w542 w5h9 w63u w6rj w7ve w882 wafs wapp wboh wcgq wfft wfpc
wh6t whgt whz3 wj0w wkhp wly7 wnei woip wtcb wual wv7n wvr8 ww4w ww5u wxbx x03o/ezzl x06t x0gm x1h3 x1pe x1wl x2ua x39w x69e x6zb x8h1 x8n5 xb1e xd70
xdr1 xdr3/42xi xgbn xgho xgpo xgwn xio5 xjoh xk20 xmto xnri/m5ny xnzr xo9u xonp xr5z/xr5l xr60/xr5l xr61/xr5l xr62/xr5l xstq/42xi xsz3 xw3a xxa1 xymm
y07h y07w y1a8 y1ft y2zi y47a y4ri y5vb y6bq y7j4 y7wd/42xi y8dm y8iz y8pc ycgl ydmf ygfg yhe7 yhxb yjl9 yjyk ykq0/m5ii yl7q ym2t yovc yqi2 ys0e ysif
ysx3 ytw8/dj0h yuly/gh2j yvmn yw1t ywte yx5g/yx51 yzsg z0d9/07pk z0ge z2da z2x5 z4cc z4od z53r z54i za6l zbr6 zd1e zda3 zdtt zekg zfat zg35 zhsw zjua
zjyi zkwt znv5 zo81/afx8 zq34/3h35 zq35/3h35 zqt1 zrau/zzp9 zrdo zs2i zt6g zv17 zvqz zxy5 zzl7 zzpo/zzp9
]]

local function hash(s)
    local h = 7
    for i = 1, #s do
        h = (h * 31 + string.byte(s, i)) % 1679609
    end
    local d, out = "0123456789abcdefghijklmnopqrstuvwxyz", ""
    for _ = 1, 4 do
        local m = h % 36
        out = string.sub(d, m + 1, m + 1) .. out
        h = (h - m) / 36
    end
    return out
end

local known, tokens = {}, {}
for tok in string.gmatch(WANT, "%S+") do
    tokens[#tokens + 1] = tok
    for h in string.gmatch(tok, "[^/]+") do
        known[h] = true
    end
end
local map, extras = O.Keys()
local have, stray = {}, {}
for k in pairs(map) do
    local h = hash(k)
    have[h] = true
    if not known[h] and not extras[k] then
        stray[#stray + 1] = k
    end
end
table.sort(stray)
local missing = {}
for _, tok in ipairs(tokens) do
    local hit = false
    for h in string.gmatch(tok, "[^/]+") do
        if have[h] then
            hit = true
        end
end
    if not hit then
        missing[#missing + 1] = tok
    end
end
print("optui: " .. O.Rows() .. " rows; rows that are not an exported text: " .. #stray)
for _, k in ipairs(stray) do
    print("optui stray: " .. k)
end
print("optui: exported texts with no row: " .. #missing .. " of " .. #tokens)
print("optui none: " .. table.concat(missing, " "))
check("optui: the fingerprints were read", #tokens > 1000, tostring(#tokens))
