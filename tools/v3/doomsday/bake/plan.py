# the plan of the street: the eye stands at (0, 0) and looks along y; the street is about 30 m wide. (read by city.py)
# left row
building(-27, 40, 6, 7, 9, 101, cut=(.55, (-.9, .3), 5.), bites=[((9, -10, 24), 8.5)], style='punched', mat=brick, fire=1)
building(-29, 72, 7, 6, 19, 102, cut=(.42, (.9, -.5), 7.), bites=[((12, -8, 34), 9.), ((13, 6, 14), 6.)], style='ribbon', fire=2)
building(-28, 104, 6, 6, 15, 103, cut=(.6, (.4, .8), 7.), bites=[((10, 0, 30), 9.)], style='fins', fire=1)
building(-31, 140, 7, 7, 27, 104, cut=(.35, (.8, .4), 9.), bites=[((13, -6, 58), 11.), ((12, 4, 30), 8.)], style='glass', fire=1)
building(-29, 186, 7, 8, 21, 105, cut=(.5, (-.3, .7), 9.), bites=[((12, 0, 50), 12.)], style='punched')
building(-32, 240, 8, 8, 33, 106, cut=(.4, (.9, 0), 10.), style='ribbon')
# right row
building(28, 46, 7, 7, 13, 201, cut=(.6, (-.8, -.6), 6.), bites=[((-12, -9, 26), 9.5), ((-12, 6, 40), 8.)], style='ribbon', fire=2)
building(27, 80, 6, 6, 11, 202, cut=(.5, (.7, .5), 6.), bites=[((-10, 0, 26), 8.)], style='punched', mat=brick, fire=1)
building(31, 116, 7, 7, 24, 203, cut=(.45, (-.9, .2), 9.), bites=[((-12, -8, 52), 11.), ((-13, 6, 24), 8.)], style='fins', fire=1)
building(30, 160, 7, 7, 17, 204, cut=(.55, (.2, -.8), 8.), bites=[((-12, 0, 40), 11.)], style='punched')
building(33, 205, 8, 7, 30, 205, cut=(.4, (-.8, .4), 10.), bites=[((-14, 0, 70), 13.)], style='glass')
building(32, 262, 8, 8, 24, 206, cut=(.5, (-.5, .5), 10.), style='fins')
# the tower that fell against its neighbour across the street
build(TOWER); building(-25, 172, 5, 5, 26, 301, cut=(.34, (.6, .3), 9.), bites=[((8, -8, 66), 7.5), ((-8, -9, 40), 6.), ((6, -9, 26), 4.5)], style='punched', bay=3.9, lean=math.radians(26), sink=4); build(STREET)
# the skyline behind
r = np.random.RandomState(5)
for i in range(34):
    a = r.rand() * 2 - 1; y = 340 + 560 * r.rand(); X = a * y * .62
    if abs(X) < 34 + y * .02: continue
    building(X, y, r.randint(5, 10), r.randint(4, 8), int(18 + 40 * r.rand() * (1 - .4 * abs(a))), 400 + i, cut=(.25 + .4 * r.rand(), (r.rand() * 2 - 1, r.rand() - .5), 12.), bites=[((r.rand() * 30 - 15, -8, 40 + 60 * r.rand()), 10 + 8 * r.rand())], style='ribbon', detail=0)
for i, (x, y, s, h, n) in enumerate([(-17, 46, 8, 4.2, 2600), (-16, 34, 6, 2.6, 1500), (-17, 74, 8, 5.5, 2200), (-15, 104, 9, 5, 1700), (-16, 140, 10, 6, 1500), (17, 50, 9, 5.2, 2800), (15.5, 35, 6, 2.4, 1500), (16, 82, 8, 4.6, 2000), (18, 118, 9, 6.5, 1700), (15, 160, 12, 7, 1500), (-4, 172, 12, 6, 1800), (-15, 200, 12, 7, 900), (17, 210, 12, 7, 900), (4, 104, 3.4, 1.5, 420), (-5.5, 62, 2.6, 1.1, 300)]):
    pile(x, y, s, s * 1.25, h, n, seed=40 + i)
# what was left standing in the street
bus(4.4, 60, -.25, .97, yaw=math.radians(38), roll=math.radians(-11), pitch=math.radians(-5))
car(-4.6, 47, -.38, .30, yaw=math.radians(150), roll=math.radians(9), pitch=math.radians(6)); car(8.2, 45, .35, .72, yaw=math.radians(22), roll=math.radians(-14), pitch=math.radians(-8)); car(-1.6, 88, -.3, .05, yaw=math.radians(75), roll=math.radians(16))
lamp(-11.5, 50, 1, .10); lamp(11.8, 62, -1, .42); lamp(-12, 88, 1, .30); lamp(12, 104, -1, .06); lamp(-12, 128, 1, .05); lamp(12.5, 150, -1, .25)
cable((-16, 66, 27), (17, 74, 24), 7.5); cable((-16, 67, 25), (17, 78, 19), 6.); cable((-16, 98, 38), (16, 112, 41), 9.); cable((-15.5, 60, 15), (-9, 57, .2), 1.2, n=12); cable((16, 90, 30), (13, 84, 6), .5, n=12); cable((14.5, 44, 21), (12.5, 45, 7), .4, n=10)
