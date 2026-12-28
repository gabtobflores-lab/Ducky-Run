# the plan of the street: the eye stands at (0, 0) and looks along y; the street is about 30 m wide. (read by city.py)
# left row
building(-27, 40, 6, 7, 9, 101, cut=(.55, (-.9, .3), 5.), bites=[((9, -10, 24), 8.5)], style='punched', mat=brick, fire=1)
building(-29, 72, 7, 6, 14, 102, cut=(.42, (.9, -.5), 7.), bites=[((12, -8, 30), 8.), ((13, 6, 14), 6.)], style='ribbon', fire=2)
building(-28, 104, 6, 6, 15, 103, cut=(.6, (.4, .8), 7.), bites=[((10, 0, 30), 9.)], style='fins', fire=1)
building(-31, 140, 7, 7, 21, 104, cut=(.42, (.9, .4), 9.), bites=[((13, -6, 46), 10.), ((12, 4, 26), 7.)], style='glass', fire=1)
building(-29, 186, 7, 8, 17, 105, cut=(.5, (-.3, .7), 9.), bites=[((12, 0, 50), 12.)], style='punched')
building(-32, 240, 8, 8, 33, 106, cut=(.4, (.9, 0), 10.), style='ribbon')
# right row
building(28, 46, 7, 7, 13, 201, cut=(.6, (-.8, -.6), 6.), bites=[((-12, -9, 26), 9.5), ((-12, 6, 40), 8.)], style='ribbon', fire=2)
building(27, 80, 6, 6, 11, 202, cut=(.5, (.7, .5), 6.), bites=[((-10, 0, 26), 8.)], style='punched', mat=brick, fire=1)
building(31, 116, 7, 7, 24, 203, cut=(.45, (-.9, .2), 9.), bites=[((-12, -8, 52), 11.), ((-13, 6, 24), 8.)], style='fins', fire=1)
building(30, 160, 7, 7, 17, 204, cut=(.55, (.2, -.8), 8.), bites=[((-12, 0, 40), 11.)], style='punched')
building(33, 205, 8, 7, 30, 205, cut=(.4, (-.8, .4), 10.), bites=[((-14, 0, 70), 13.)], style='glass')
building(32, 262, 8, 8, 24, 206, cut=(.5, (-.5, .5), 10.), style='fins')
# the tower at the end of the street, still standing: it is going to fall towards the eye
TWX, TWY, TWW = -2.0, 186., 5 * 3.9; TBOX = (.42, .12, .56, .66); WBOX = (.30, .52, .70, .72)
build(TOWER); building(TWX, TWY, 5, 5, 31, 301, cut=(.16, (.7, -.5), 9.), bites=[((9, -9, 88), 8.5), ((-9, -9, 62), 6.5), ((5, -10, 39), 5.), ((-10, -6, 24), 4.5)], style='punched', bay=3.9)
from mathutils import Euler
def lies(cx, cy, cz, len_, pitch, yaw, roll):   # a piece of it, tipped over towards the eye: its foot is the end that is farther away
    M = np.array(Euler((math.radians(pitch), math.radians(roll), math.radians(yaw)), 'YXZ').to_matrix()); return lambda v: (v - np.array([0, 0, len_ / 2])) @ M.T + np.array([cx, cy, cz])
build(WRECK); building(TWX, TWY, 5, 5, 6, 311, cut=(.75, (.9, .6), 8.), style='punched', bay=3.9)
building(0, 0, 5, 4, 10, 312, cut=(.35, (.5, -.7), 7.), bites=[((8, -8, 24), 12.), ((-9, 7, 30), 9.), ((9, 7, 8), 8.)], style='punched', bay=3.9, lay=lies(-4.5, 152, -1.2, 37, 80, 9, 17))
building(0, 0, 5, 3, 7, 313, cut=(.4, (-.7, .6), 7.), bites=[((-8, -6, 14), 9.), ((6, 5, 22), 8.)], style='punched', bay=3.9, lay=lies(3.2, 112, -.6, 26, 104, -21, -24))
building(0, 0, 3, 3, 5, 314, cut=(.5, (.7, .7), 6.), bites=[((3, -5, 14), 5.)], style='punched', bay=3.9, lay=lies(-5.6, 86, -.8, 18, 58, 31, 14))
building(0, 0, 3, 2, 4, 315, cut=(.5, (-.7, .3), 6.), style='punched', bay=3.9, lay=lies(6.5, 92, -1.5, 15, 38, -38, -20))
WFIRES = [(-3.5, 120, 5.5), (3.5, 133, 7.), (1.5, 98, 3.2), (-6.5, 98, 3.)]; TFIRES = [(3.5, 179, 87), (-7.5, 179, 61), (3., 179, 38)]
keep, rub = rub, wrub
for i, (x, y, s, h, n) in enumerate([(-2, 168, 11, 10, 1500), (-3, 144, 10, 8, 1500), (1, 124, 10, 7.5, 1700), (2, 101, 9, 5.6, 1900), (-5, 88, 6, 3.4, 1000), (3.5, 81, 5.5, 2.8, 900), (-1, 72, 4.5, 1.7, 700)]): pile(x, y, s, s * 1.4, h, n, seed=70 + i, big=4.2)
rub = keep
build(STREET)
# the skyline behind
r = np.random.RandomState(5)
for i in range(34):
    a = r.rand() * 2 - 1; y = 340 + 560 * r.rand(); X = a * y * .62
    if abs(X) < 34 + y * .02: continue
    building(X, y, r.randint(5, 10), r.randint(4, 8), int(18 + 40 * r.rand() * (1 - .4 * abs(a))), 400 + i, cut=(.25 + .4 * r.rand(), (r.rand() * 2 - 1, r.rand() - .5), 12.), bites=[((r.rand() * 30 - 15, -8, 40 + 60 * r.rand()), 10 + 8 * r.rand())], style='ribbon', detail=0)
for i, (x, y, s, h, n) in enumerate([(-17, 46, 8, 4.2, 2600), (-16, 34, 6, 2.6, 1500), (-17, 74, 8, 5.5, 2200), (-15, 104, 9, 5, 1700), (-16, 140, 10, 6, 1500), (17, 50, 9, 5.2, 2800), (15.5, 35, 6, 2.4, 1500), (16, 82, 8, 4.6, 2000), (18, 118, 9, 6.5, 1700), (15, 160, 12, 7, 1500), (-4, 178, 13, 5, 1800), (-15, 200, 12, 7, 900), (17, 210, 12, 7, 900), (-5.5, 62, 2.6, 1.1, 300)]):
    pile(x, y, s, s * 1.25, h, n, seed=40 + i)
# what was left standing in the street
bus(4.4, 60, -.25, .97, yaw=math.radians(38), roll=math.radians(-11), pitch=math.radians(-5))
car(-4.6, 47, -.38, .30, yaw=math.radians(150), roll=math.radians(9), pitch=math.radians(6)); car(8.2, 45, .35, .72, yaw=math.radians(22), roll=math.radians(-14), pitch=math.radians(-8)); car(-10.8, 84, -.2, .05, yaw=math.radians(35), roll=math.radians(12))
lamp(-11.5, 50, 1, .10); lamp(11.8, 62, -1, .42); lamp(-12, 88, 1, .30); lamp(12, 104, -1, .06); lamp(-12, 128, 1, .05); lamp(12.5, 150, -1, .25)
cable((-15.5, 60, 15), (-9, 57, .2), 1.2, n=12); cable((16, 90, 30), (13, 84, 6), .5, n=12); cable((14.5, 44, 21), (12.5, 45, 7), .4, n=10)
