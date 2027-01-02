/// The ten figures of the app's own letters, each told by the dots that fill
/// it: the start draws the days promised with them, one spark to a dot.
library;

import 'dart:ui';

/// How tall the figures stand, as a share of the size they are set in.
const double kDotsTall = 0.722;

/// A figure: how far it moves the next one on, and its dots, both as shares
/// of the size it is set in, from its left and from its top.
typedef DotFigure = ({double wide, List<Offset> dots});

/// The figure of [digit], 0 to 9.
DotFigure dotFigure(int digit) {
  final (double wide, String said) = _figures[digit];
  return (
    wide: wide,
    dots: [
      for (int i = 0; i + 4 <= said.length; i += 4)
        if (int.parse(said.substring(i, i + 4), radix: 36) case final int p)
          Offset(p ~/ 1000 / 1000, p % 1000 / 1000),
    ],
  );
}

/// Width, then a dot every four letters: x and y in thousandths, in one
/// number, in base 36.
const List<(double, String)> _figures = [
  (
    0.688,
    '70bm6tee67sv61lu5f8j4tmz48tc3pjd39cl2se12eio23qj1tq61jps1csl18yj154h'
        '12tz11b911c311cx14gv18cl1ejl1kql1sh623as2h7g2ucd3ak93t3f4d604y0e5jme'
        '66rv6dp36zb379cy7mgh83g589lk8uf799u59m5w9wy2a33ha6xjaarlad23aektag3j'
        'ag2pag1vag11ag07aeftac3na8zpa53z9ywz9spz9hwc93zp8ojj83p67xi58knj97t0'
        '9tf2ae9faxkcbgv9bwbeca82cnczcxetd4dmdakmdgrmdjvkdm7qdns4dnsydntsdkri'
        'dgxgdas1d4mlcwxlcm5gc9tpbv6kbezsay18aer99txm98c35v5w5fpr53cm4vm14on9'
        '4ig94g434d054c7j4an5492r491x4913490948zf4c1p4ec74i694obo4v8w57kn5ko6'
        '7gjp9boq9soea51jaebnakioarhoattzaw65aza3b02tb03nb04hb05bb065azf7axwh'
        'avlzarrxamecaepea4p19rlib79abmo8byzzc9s4ci8wcrh6cxmld0ovd2zdd4i3d2xp'
        'd0ljcxhlcralci07cbt6c1rcbn2wb9694z294kf43x9w3h3431o52q482fc325bp1z6a'
        '1rhn1nnl1m4v1m6d1nqr1q2x1w9x238p29fq2jhk32t13hhg3z8v4kue4d3u46wu40pt'
        '3xlv3v9p3sxj3rd53psr3p053ozb3oyh3oxn3pok3squ3v1c40ew46kc4xzbb97kbmch'
        'bbkbbeo9c09rc9k6cfr6chbkcjnqbjeibjdobil0bik4bjfcbjg6bjh0biq2c4c2cahi'
        'cebkbv3ibmmrbb2t3p6g3i7o32ri2spn39o7383t36jf35qt29ce2bok2inc25ge26yl'
        '27pj2emr2ks72qxm31ps3bq536ej35nm35og35pa',
  ),
  (
    0.48,
    '6fhm6x906x9u6xao6xbi6xcc6xd66xe06xeu6xfo6xgi6xhc6xi66xj06xju6xko6xli'
        '6xmc6xn66xo06xou6xpo7aul7voz8iue94ge8ug187ap7k5d6x0169up5mpd4zk14cep'
        '3p9d32412eyp1rtd1kul27zs2v4z3fyl3t243t1a3t0g3szm3sys3sxy3sx43swa3svg'
        '3sum3sts3ssy3ss43sra3sqg3spm3sos3ot2369w2j4k1vz81bwn1rbl2egx31m93orl'
        '4bws4xia5ibx6d746dzt6e0n6e1h6e2b6e356e3z6e4t6e5n6e6h6e7b6e856e8z6e9t'
        '6ean6ebh6ecb6ed56edz6eet6fz96t4662465eyu4rti44o649a04cc54cbb4cah4c9n'
        '4c8t4c7z4c754c6b4c5h4c4n4c3t4c2z4c254c1b4c0h4bzn4byt48ug4v7s5f9n5ups'
        '5any5uqm5urg5usa5ut45uty5uus5uvm5uwg5uxa5uy45uyy5uzs5v0m5v1g5v2a5v34'
        '5v3y5v4s53dh4vm64vlc4vki4vjo4viu4vi04vh64vgc4vfi4veo4vdu4vd04vc64vbc'
        '4vai4v9o',
  ),
  (
    0.629,
    '668a5q1i55754jll3x893d6f2twf2bea1xix1nik1glc1fue1i6k1vbh2eme31rr3ndb'
        '44bv4c0v4crt4cqz4cq54jnc4tnq6n7y746i7adi7rd683qb8ap48eku8gx08gxu8gyo'
        '8ffy89ai83527scx7g1671e16l79648p5na555js4zec4ekp4krq57x357xx5ssb66oy'
        '6jtv6wys7avf7smu8f0o90mo9ns0aax9awirbf0wbufvc4g8cc58cianclcxcnnfc21w'
        'bnerb77zamec9z909c3o8oy981ss7g6s6tsz686z4ksp45dq41jo3xpm3rk73c582qjq'
        '23ee1k3i16yl14mf16wx1gxa1wc82h5v30fu3jpu66l26pv17aoo7tyn8esa8wio9fsn'
        '9xj1aehlatwjb7rwbik1bophbsjjbsipbmbobfcwb5b1apuwa83h9n9492er8gsq7tnb'
        '8bf38xsv8qvn8xuh906p91ra91s491sy8xz28r1v8kwf8r3f85hw7rmj9adf9svka8aj'
        'am5vaw69b5emb7p4azy1apw6a84g9pla44yu3wi231my2koe2ao122z121gd2d1w342b'
        '3ovp3tgy3tg43tro39px3jrt3fxr3c3p34eq2eyd1vnh1q7y1xwy2dbw6p7571ka7k2g'
        '85og8stx9ju7a6zjazj8bjl2bjlyb9llasn1a71k9g1h8sw0879y7kvt9fkx9hx3a52g'
        'afw3am33ajsxaakd9xgu9fqh9l2z9l259l1b3bqi2q4d2xtd2ols2yy32v412nf285pj'
        '8qjw95yu9vfkag9x',
  ),
  (
    0.577,
    '2j2j1z0o1v6m1s4c1ptu1njc1kh21jq425c42fci2j6k2typ3e0k415w4ob85bgk5ylw'
        '6lr878wk7w1w8j788iga81hq7kj674ce7kka74di6ney67zz5sju5d4v4w6b4iaz4sct'
        '5fi562nh6psy7anc7rn084058bqp8fmf8h6t8h7n8h8h8b31845u7qah79bx7gap83fw'
        '8p1e99v19t50aaveaqacb0aqb7zpbewxbfnvbev9b7whaxumakppa4ht9jng8yt28d72'
        '7q1l72w76fqu5u4t6fod85dj8n3s95lr9l0pa0fnagmfaw1ebbgcbidkav84a82s9kxg'
        '8xs48ams7nhg70c46d6s5q1g52w44fqs3slg2u8h3fuh3van41hn41ih41jb44n94h0e'
        '4y025jm254744h1p3vfo39to2ozb25oe1ooq1cbl15ct15bz19611okz66rg6nr42unw'
        '2cxz2anh2xso3pkj4cpv4zv75n0j6a5v6xb77kgj87lv940w9sp5a8vx99dh8m857z2t'
        '7bxh6os561mt5ehh4rc5446t7sdp8fj68fk08r5f8y4c92029213921x8yzu8sue8moy'
        '99u59rkja6zhaijdaq8davlzau1lanujac919xkl92ow39p12nb91xv21omu1vlm29ie'
        '2r9t3c463i9m3hgt3hfz3699414i4o9u5bf65yki6lpu78v67w0i8j5u96b99dis9i6a'
        'a5cb9laxa98ia3329ve32y5y2y6s2b0k2fme',
  ),
  (
    0.644,
    '72mo6h145w7i5j3z5f9x5j5n5tz9641465li62j85onv598x4ttz4ef03z023jl43465'
        '2or729c91sdp1cyq0xjs0njf14j31rof2etr27uy21ny2imi2y1g3dgf3tn749254q0p'
        '55fn5kum61t66h846xew7ctu7tse897d8omb91pu97va9bpc95ib8qtw86rb9xg09h98'
        '90ao8jc4835c7m6s79397943794x795r796l6m1d6fvx5sql5mjl4ze94sh145bp3z4p'
        '3bzd35tx580w5ue86hjf71l979a9799f798l797ra98navlzaon6a971a967a95da94j'
        'a93pa92va921bbshbir9c5wlbyxtaat1aatvaaupakwkb5qxbrcxbybqbb6fao13a0vr'
        '9dqf8ql383fr7gaf6t5365zr7e816smh67sv61nm67um6hwh6pn1786c7nlb83098fc0'
        '8q3x8j4w6owd946e9l4y9psu9pto9pui9pvc9pw69px09pym9pzg9q0a9q14a1mj9252'
        '8ezq7rue7rtk7u3z7u357u2b7u1h7u0b7tzh7tyn7txt87148n7w78ud6osj6so972q3'
        '7pve7zvr81eh96it96jn96kh96lb96m596mz8dbf8dcc8dd68de08deu96q996pf96ol'
        '8dac8d9i8d8o7gkw',
  ),
  (
    0.598,
    'bcydbj5dbczyb6uias7dacsf9tig97wy8mbe7z677c0x6ovl61q75ekq4s6y451h3jff'
        '2xtv2xup2xvj2xwd2xx72xy12xyv2yrh3l4t42v64oh75aui5gzy645764616ps17ame'
        '7rm287288ess8kzt8mk78nct8ndn8neh8jkf8bvf7zjo7k4q70uq6jw65z1t5dft4wh9'
        '49bs3npr32ve2ist21t51nwh1g5x1ca71g491sg02bpz2yv63l8z41gv48fn48gh48hb'
        '499x4k3k7k5n85r78rcq9c6d9x00ad6saslqb5p9bfpmbjjobndqbncwbl0qbetqb403'
        'aq3gaana9svw981j8mfi801q7cwb3i2j31vr2fif25gk25fq25ew25e225d825ce25bk'
        '25aq259w25922588257e27hw2sbj3fgy40bc4lxc57jc5uot6hua74zo7s528fae92fo'
        '9pkvaaeiatoh30223n7r48tr4v7k5gtk63yy6r4d7e9r81f48okg9e11a2pqaobaa51w'
        '9lrx8us2896j7m1a6yvy6bqk5ol34put448t3hv12upp2oi97m6d83618im78y159i3r'
        'a1epaguvarohaxvib3ayb3bsawelaopla8j89t4a98ap8mp58y8u95xs9887987d986j'
        '96m5949u8y2t3m1w35u02ios21q81xw724382mmt35xq3q0b3p7f3p6g3a463whz4i3z'
        '53pz5qvf6e0u71687obl8bh19ft79v9da5b79rfvag52aihaaen8a6y89pzo9rhe35v6'
        '2ipw2oww35wk',
  ),
  (
    0.631,
    '7acq7o9d83oc8qtp9d7i9ytiajnvb2ysbj6obwblc2ilc2jfbuugbenoasaca5509jiy'
        '95mb91ql91pr91ox8uq48f9z70cd6kw76d775xr25bdq4ps846i93n89369p2q2x2cze'
        '22z11s6w1khw1ecg1871154r12u911bj11cd11d714h518cv1ejv1kqv1shg23b22h7q'
        '2v4d3c413vey4g9b51vd5nhd5y9j5h9v53d74sjl4mck4g5k4c9u495w48da46sw48bm'
        '4m6z535j5d5w5yrw65p46rao6rbi7egv802x8im48y2998449eb49i6u9jr89js29jsw'
        '9fyu989v8y9h8hax7zkk8f0p925w9nrea8l1arv0b81sbngrc0kacaknchhvci8tcjrj'
        'ci75cc04c49kbr4nbbohatx3a92q9ngp91up8epb7rjz4ajc4aii4eck4i6m4oc24v99'
        '559n5id6488u46q46jvj6txe78ki7ose9fjma15oakglb1g9bel6bigwbarwagoz9v2x'
        '9l0m9kzs9jfc4z2b4lys3uys3e08304v2oky2ekl23111w3t1s9r1ofp1m571m6n1m7h'
        '1q371wa923912azl2l1g321g3fy33xph48hn41iu3vbu3rg43p3y3njk3lz63lyc3tn7'
        '3ng63lvs3nei3ox83sr53v1n40f946kp8il395qf9rcfacyjb37obh4bbqegbwlgbyxw'
        'by6ybr9qbh9fb3e9anzaa5h59lfa9tvqa1kha4mma4lsa4kya30ka0oe9sxu9i474kv0'
        'a2q7a4anarfzavbpa86da59iag34aze1akqwanuubbrsbevyb9icazi2anvt3ahk36lu'
        '349o32pa2esb27tj270x23wz26yx299f2d3h2j8x2q6436e0343i32kx32lr32ml32nf'
        '32ob3a7z37vt',
  ),
  (
    0.537,
    '1s2b1abx181f16ip148712ph10ez0yw9118f1odo1vav21gb27lr2q3w3d9840ek4njw'
        '5ap85xuk6kzw78587vak8ifw8omx8ark7w4f7jso755k6ra76deu5yrq5kwd57104sdw'
        '4g2542ym3sy83i633ah334bo32sy32ts39sk3m5p435d4orf5bww5z266jvt70ud7auq'
        '7atw76y66tt96hg464b75y475y3d60dv682v6i386v6r78aa7m5n800z8d4i8qzv943e'
        '9hyr9v2aa85tam15az4obbgfb7kpakf89x9w9a4k8mz87ztw7cok6pj862dw5f8k4s38'
        '44xw3hsk2un823no1rca1ptk1pue2cz1304a3n9m4aey4xka5kpm67uy6v0a7i5m85ay'
        '8sga9br69spna6l0akg99lpx8ykl8bf97o9x714l6dz95qtx53ol4gj93tdx368l5mh6'
        '57u14via4ier48ee3xm93rgt3nn83riy46zf51v05p0c6c5a6p8t6p7y687o5v2r5ipk'
        '5etc2f913bo93ytl4lyx59495w9l6jex76k97tpl8gux94094wbf4mb14g5m498e4998'
        '4gzs545j5rav65xy5yz65l2j57xm4vlt57yy5isl',
  ),
  (
    0.634,
    '6piq69by5mym55784jlo3ys23dyf2uog2eho1zuj1pu61fts1cri1c0k1ecq1m3b1z88'
        '2d4v2u4j3dfg3xi14jvv4cyn4tyb57to5uyy6hcr72yr7nt485kj8mk78yxc96nw99ru'
        '99so96qe8wq18iuo8p1o83g57ilr70ve6ic760lu5qjz5b514nzn41lv3fzu2v5h2buk'
        '1wef1k1a1d2h1aqb1d0t1kpt1zcy2fjq30dc3l6z4jxy4g3w4c9u4cao4cbi4iii4opj'
        '53dy9c6s9xscailyb1vybiuiby9gc89tcef9cfxzcdltc5v9br6tbbqoavisaaoe9pu1'
        '96j49ly3a6rparlcbavbbqaac2m1cab0ch88cfnuc9guc1q9bn1ub7loapuaa4zx9jdw'
        '8xrw8amf7tnv7fr88cys8tyg96bl9dad9h639hyp9hzj9fp199jl8yrg8mfp87sk7kn8'
        '70kn6e6t5uvw5eo04z7v4m2y4fvx4c074aft4byj4i3z4v7i9lq1a6ke9sp19yw2a2rs'
        'a2sza2tt9yzw9sugaeghaxqgbd5ebn5sbu2zbu25bn3dbd1iaz4v9i2b8mh692p29njh'
        'a8dvarorbev1bowvbv49bqifbfqaay08ag9u9vg79t419tum9tts9rhm9jr296m58r5z'
        '89el7q3o759b6jna5y1a5avy4npz41c53i182yqb2ja626x11z6g1z4w25ab2fap2yk7'
        '3h2d41463r4t3pm33r6h3tin41984ee54tua59ag5r1u6bw96xib7icp3z3m3v9k3rfi'
        '3rgc3rh63ttc40s54cdq3p8g34e22l36276i1zfy1wbt23912h4a2yuoam1aazxyb6wq'
        'akjeam3ub00haklj8es58v019bzp9rfvael7au1ca8fyad3hb76ib7z4b0a4anydad4n'
        '5eq24rk24c3x3wnr3jiu343w2qyz2j8e2gw82n1o2xtt37wg3bs836l72qef2h672nd7'
        '32tj386b',
  ),
  (
    0.633,
    '63x06jd56ys478ty7o8x8bee8xs89huta15qajowaz52bd1pbn3kbxx6c447cab7ce6x'
        'ci2ncjn1cjnvcjopche7cebxc86hc4cfbwngbmn2bbuxazj6ak48a4p99m7492598hbm'
        '7vq379cr6twl6jw864g25p145ez94wg34k2y4iik4ihq4gxc46vh3p4331ym2etd1vje'
        '1ifv1g5d1k131u2y27zl2qir3ald3wz74il77g9v7vou8b3s8l458r9l8y6t94c896mq'
        '9ags9bzi9di89e968yt18im97xsm7cyz6xiu6adg5org55gj4q0d4cvg46og42sq418c'
        '417i416o483w4e9b4o9p55895oi859224lwv40bd3fhr2w7r2ehe1xiu1kfb1cqb16kv'
        '12qt118312sh18zi1jt41w692bmf2uxc3frp41dp4oj55bok5ytw6lz395q89fqm9e68'
        '9ddm9a9o97xi91qh8urp8n15894h7toc8ty49e0p9xbm9d9r9jgs9pns9tji9wng9xg4'
        '9z0i9z1h9sw19z3g9xkq9wts9vb29t0k9p6i9i9b9c3v95yf8v6a9t3waau5aopiazhn'
        'b9i0bh70bqf5bu97by39byu7bysrby05bu4fbn5nbgymb6wsaw35aebd44yu3kwz3r3z'
        '3kyk3h4q3h5k3h6e3hz03luq3sti456n4kmt44g13i292xzn2gzz23v21tt81nm71m1o'
        '1s6k1z3s2bfj2yjx51mh3m1r3wve3xo03xou41kr3eff2uct2ewo243121qv2dar2ykw'
        '2okj2ek727n026w22ars2ktm308l2xwf2xvj35o03bv032rv3dli2srx36oka4n0aend'
        'aonqawcqb39yag4nagvlaiebaidhaicnaibiaiajagq5axopaedsac1mb5f9bbm9bd6n'
        'bfitbes9bd9j',
  ),
];
