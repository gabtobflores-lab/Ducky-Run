# the plan of the avenue: the eye at (0,0) looks along y; about 40 m from wall to wall, open beyond 200 m, where the last tower stands alone
LAYER = WHAT; r_ = math.radians
if LAYER in ('street', 'mirror', 'air0', 'air1'):
    # left, near to far
    building(-34, 50, 6, 7, 13, 101, 'punched', mat='brick', glass=.55, cuts=[(.75, -.35, .62, 30)], bites=[((11, -6, 15), 5.)]); FIRES += [((-24, 42, 21.5), 900), ((-25, 58, 14), 700)]
    building(-35, 88, 7, 7, 17, 102, 'ribbon', glass=.8, cuts=[(.62, .30, .72, 41)], bites=[((13, 11, 20), 5.)]); FIRES += [((-24, 84, 30), 2200)]
    building(-37, 126, 7, 7, 24, 103, 'curtain', glass=.88, bare=62, cuts=[(.80, -.25, .55, 58)], bites=[((14, 9, 34), 6.)]); FIRES += [((-25, 122, 50), 4200)]
    building(-34, 166, 6, 7, 20, 104, 'punched', glass=.55, cuts=[(.3, -.7, .65, 47)]); FIRES += [((-24, 158, 34), 2600)]
    # right, near to far
    building(35, 60, 7, 8, 13, 201, 'ribbon', glass=.75, cuts=[(-.85, -.3, .50, 33)], bites=[((-13, 6, 20), 6.)]); FIRES += [((23, 54, 26), 1500), ((22, 66, 18), 1200)]
    building(36, 98, 7, 7, 20, 202, 'fins', glass=.8, cuts=[(-.7, -.3, .65, 56)], bites=[((-14, -8, 44), 9.), ((-14, 10, 22), 5.)]); FIRES += [((23, 94, 41), 3600)]
    building(33, 134, 5, 6, 14, 203, 'punched', mat='brick', glass=.55, cuts=[(-.5, -.4, .75, 38)]); FIRES += [((23, 128, 24), 2200)]
    building(41, 176, 7, 7, 30, 204, 'curtain', glass=.82, lean=(-.13, -.03), bare=92, bites=[((-13, -6, 66), 10.)], cuts=[(.55, -.4, .74, 88)]); FIRES += [((22, 170, 63), 5200)]
    tank(-37, 54, 49.4); tank(33, 137, 53.)
    for i, (x, y, sx, sy, h, n, b) in enumerate([(-22, 40, 6, 10, 3.8, 5200, 2.4), (-21, 66, 6.5, 13, 4.2, 4800, 2.6), (-20.5, 100, 7, 15, 4.2, 3800, 2.8), (-20, 140, 8.5, 18, 5., 3200, 3.), (-19, 184, 11, 18, 5.4, 2600, 3.2), (23, 44, 6, 11, 4.2, 5600, 2.6), (21.5, 78, 6.5, 14, 4., 4400, 2.6), (21, 114, 7.5, 16, 4.4, 3600, 2.8), (20, 152, 9, 18, 5., 3000, 3.), (18, 192, 11, 16, 5.6, 2400, 3.4), (4, 262, 44, 16, 5.0, 4200, 3.8)]): pile(x, y, sx, sy, h, n, 40 + i, b)
    bus(8.8, 70, -.75, .95, yaw=r_(31), roll=r_(-9), pitch=r_(-4)); car(-9.4, 50, -.62, .30, yaw=r_(160), roll=r_(8), pitch=r_(5)); car(13, 47, -.35, .70, yaw=r_(20), roll=r_(-12), pitch=r_(-7)); car(-11, 92, -.55, .05, yaw=r_(30), roll=r_(10)); car(4.6, 108, -.75, .6, yaw=r_(100)); car(-5, 140, -.6, .3, yaw=r_(12)); car(-1.5, 176, -.6, .9, yaw=r_(70))
    lamp(-15.5, 58, 1, .05); lamp(16, 80, -1, .30); lamp(-15.6, 104, 1, .20); lamp(16, 126, -1, .04); lamp(-15.6, 152, 1, .06); lamp(15.8, 178, -1, .16)
    signal(-15.6, 118, 1, 10.5, .03); signal(16, 92, -1, 9., .09)
    cable((-21, 78, 27), (21, 88, 22), 5.); cable((-21, 116, 36), (22, 112, 30), 6.); cable((-20, 84, 24), (-14, 77, .4), .8); cable((21, 60, 24), (16, 54, 2), .6)
if LAYER in ('far', 'air0', 'air1'):
    r = np.random.RandomState(12)
    for i in range(60):
        y = 340 + 1000 * r.rand() ** 1.3; X = (r.rand() * 2 - 1) * y * .60
        if abs(X) < 34 + y * .045: continue
        nf = int(16 + 40 * r.rand() ** 1.5); c = []
        if r.rand() < .6: c = [((r.rand() - .5) * 1.6, (r.rand() - .5), .7, nf * 3.8 * (.45 + .3 * r.rand()))]
        building(X, y, r.randint(5, 10), r.randint(5, 9), nf, 400 + i, ['curtain', 'ribbon', 'fins'][i % 3], cuts=c, bites=[((r.rand() * 30 - 15, -12, nf * 3.8 * r.rand()), 8 + 12 * r.rand())], lod=1, glass=.7, lean=((r.rand() - .5) * .3 * (r.rand() < .25), 0))
if LAYER in ('tower', 'air1'):
    building(TW[0], TW[1], 7, 7, TW[2], 301, 'curtain', glass=.86, yaw=TW[3], bites=TWB, cuts=TWC, bay=3.6, bare=TW[4])
