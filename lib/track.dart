import 'dart:math' as math;
import 'dart:typed_data';


const double kWorldW = 720;
const double kWorldH = 1440;
const double kRoadHalf = 64;
const double kCurb = 9;
const double kBarrier = 112;
const double kSpacing = 12;
const int kWindow = 20;

double wrapPi(double a) {
  while (a > math.pi) {
    a -= 2 * math.pi;
  }
  while (a < -math.pi) {
    a += 2 * math.pi;
  }
  return a;
}

class TrackDef {
  final String name;
  final String level;
  final int seed;
  final List<List<num>> ctrl;
  final double w;
  final double h;

  const TrackDef(this.name, this.level, this.seed, this.ctrl, {this.w = 720, this.h = 1440});
}

const List<TrackDef> kTrackDefs = <TrackDef>[
  TrackDef('Dirt Loop', 'Medium', 11, <List<num>>[
    <num>[100, 830],
    <num>[100, 600],
    <num>[105, 380],
    <num>[175, 215],
    <num>[335, 140],
    <num>[520, 155],
    <num>[640, 290],
    <num>[610, 470],
    <num>[500, 590],
    <num>[395, 715],
    <num>[380, 860],
    <num>[450, 975],
    <num>[590, 1040],
    <num>[640, 1170],
    <num>[565, 1295],
    <num>[380, 1345],
    <num>[210, 1325],
    <num>[110, 1215],
    <num>[95, 1030],
  ]),
  TrackDef('Speedway', 'Easy', 23, <List<num>>[
    <num>[110, 720],
    <num>[118, 450],
    <num>[200, 225],
    <num>[360, 150],
    <num>[520, 225],
    <num>[602, 450],
    <num>[610, 720],
    <num>[602, 990],
    <num>[520, 1215],
    <num>[360, 1290],
    <num>[200, 1215],
    <num>[118, 990],
  ]),
  TrackDef('Switchback', 'Hard', 37, <List<num>>[
    <num>[100, 830],
    <num>[100, 300],
    <num>[144, 194],
    <num>[250, 150],
    <num>[360, 150],
    <num>[470, 150],
    <num>[576, 194],
    <num>[620, 300],
    <num>[620, 395],
    <num>[583, 483],
    <num>[490, 520],
    <num>[397, 557],
    <num>[360, 645],
    <num>[360, 765],
    <num>[397, 853],
    <num>[490, 890],
    <num>[583, 927],
    <num>[620, 1015],
    <num>[620, 1110],
    <num>[576, 1216],
    <num>[470, 1260],
    <num>[250, 1260],
    <num>[144, 1216],
    <num>[100, 1110],
  ]),
  TrackDef('Hourglass', 'Easy', 41, <List<num>>[
    <num>[222, 720],
    <num>[210, 600],
    <num>[150, 480],
    <num>[108, 340],
    <num>[150, 215],
    <num>[270, 145],
    <num>[450, 145],
    <num>[570, 215],
    <num>[612, 340],
    <num>[585, 480],
    <num>[510, 600],
    <num>[498, 720],
    <num>[510, 840],
    <num>[585, 960],
    <num>[612, 1100],
    <num>[570, 1225],
    <num>[450, 1295],
    <num>[270, 1295],
    <num>[150, 1225],
    <num>[108, 1100],
    <num>[140, 960],
    <num>[210, 840],
  ]),
  // BEGIN NEW TRACKS
  const TrackDef('Long Haul', 'Long · Easy', 41, <List<num>>[
    <num>[805, 191], <num>[880, 191], <num>[955, 191], <num>[1030, 191], <num>[1104, 191],
    <num>[1179, 191], <num>[1254, 191], <num>[1329, 191], <num>[1404, 191], <num>[1479, 195],
    <num>[1550, 215], <num>[1612, 256], <num>[1658, 315], <num>[1683, 384], <num>[1691, 458],
    <num>[1691, 533], <num>[1691, 608], <num>[1691, 683], <num>[1691, 758], <num>[1691, 833],
    <num>[1689, 908], <num>[1666, 978], <num>[1617, 1033], <num>[1554, 1073], <num>[1489, 1112],
    <num>[1426, 1152], <num>[1376, 1207], <num>[1354, 1277], <num>[1363, 1350], <num>[1405, 1411],
    <num>[1465, 1455], <num>[1529, 1494], <num>[1593, 1532], <num>[1652, 1579], <num>[1684, 1646],
    <num>[1691, 1720], <num>[1691, 1795], <num>[1691, 1870], <num>[1691, 1945], <num>[1691, 2020],
    <num>[1691, 2095], <num>[1691, 2170], <num>[1691, 2245], <num>[1680, 2319], <num>[1648, 2386],
    <num>[1596, 2440], <num>[1531, 2476], <num>[1458, 2490], <num>[1383, 2491], <num>[1308, 2491],
    <num>[1233, 2491], <num>[1158, 2491], <num>[1083, 2491], <num>[1008, 2491], <num>[933, 2491],
    <num>[858, 2491], <num>[783, 2491], <num>[708, 2491], <num>[633, 2491], <num>[558, 2491],
    <num>[483, 2491], <num>[409, 2487], <num>[337, 2469], <num>[274, 2429], <num>[227, 2372],
    <num>[199, 2304], <num>[191, 2229], <num>[191, 2154], <num>[191, 2079], <num>[191, 2004],
    <num>[191, 1929], <num>[191, 1855], <num>[191, 1780], <num>[191, 1705], <num>[191, 1630],
    <num>[191, 1555], <num>[191, 1480], <num>[191, 1405], <num>[191, 1330], <num>[191, 1255],
    <num>[191, 1180], <num>[191, 1105], <num>[191, 1030], <num>[191, 955], <num>[191, 880],
    <num>[191, 805], <num>[191, 731], <num>[191, 656], <num>[191, 581], <num>[191, 506],
    <num>[191, 431], <num>[203, 357], <num>[237, 290], <num>[289, 237], <num>[356, 203],
    <num>[430, 191], <num>[505, 191], <num>[580, 191], <num>[655, 191], <num>[730, 191],
  ], w: 1882, h: 2681),
  const TrackDef('Dune Runner', 'Long · Medium', 42, <List<num>>[
    <num>[2599, 1244], <num>[2620, 1312], <num>[2638, 1379], <num>[2655, 1447], <num>[2669, 1516],
    <num>[2680, 1585], <num>[2688, 1655], <num>[2692, 1725], <num>[2691, 1795], <num>[2685, 1865],
    <num>[2673, 1934], <num>[2655, 2002], <num>[2629, 2067], <num>[2596, 2128], <num>[2554, 2185],
    <num>[2506, 2235], <num>[2450, 2278], <num>[2388, 2311], <num>[2323, 2336], <num>[2255, 2352],
    <num>[2185, 2359], <num>[2115, 2360], <num>[2045, 2356], <num>[1975, 2350], <num>[1905, 2350],
    <num>[1839, 2371], <num>[1790, 2421], <num>[1757, 2483], <num>[1730, 2547], <num>[1704, 2612],
    <num>[1676, 2677], <num>[1647, 2740], <num>[1614, 2802], <num>[1576, 2862], <num>[1534, 2917],
    <num>[1485, 2967], <num>[1428, 3008], <num>[1363, 3034], <num>[1293, 3039], <num>[1226, 3021],
    <num>[1166, 2985], <num>[1115, 2937], <num>[1071, 2882], <num>[1033, 2824], <num>[998, 2763],
    <num>[965, 2701], <num>[932, 2639], <num>[894, 2580], <num>[851, 2525], <num>[800, 2477],
    <num>[743, 2437], <num>[682, 2402], <num>[620, 2369], <num>[558, 2336], <num>[498, 2300],
    <num>[440, 2260], <num>[386, 2216], <num>[337, 2166], <num>[293, 2111], <num>[256, 2052],
    <num>[226, 1988], <num>[205, 1921], <num>[193, 1852], <num>[190, 1782], <num>[196, 1712],
    <num>[210, 1644], <num>[233, 1577], <num>[262, 1514], <num>[299, 1454], <num>[342, 1399],
    <num>[390, 1348], <num>[442, 1301], <num>[498, 1259], <num>[558, 1222], <num>[619, 1189],
    <num>[683, 1159], <num>[747, 1132], <num>[812, 1104], <num>[873, 1070], <num>[925, 1023],
    <num>[957, 961], <num>[974, 893], <num>[985, 824], <num>[994, 754], <num>[1003, 685],
    <num>[1015, 616], <num>[1031, 547], <num>[1051, 480], <num>[1076, 415], <num>[1108, 353],
    <num>[1149, 295], <num>[1199, 247], <num>[1259, 211], <num>[1326, 192], <num>[1396, 192],
    <num>[1464, 208], <num>[1529, 234], <num>[1591, 267], <num>[1651, 303], <num>[1710, 341],
    <num>[1771, 377], <num>[1833, 410], <num>[1896, 439], <num>[1961, 466], <num>[2026, 492],
    <num>[2090, 522], <num>[2151, 555], <num>[2210, 594], <num>[2264, 638], <num>[2314, 687],
    <num>[2360, 740], <num>[2400, 797], <num>[2437, 857], <num>[2470, 919], <num>[2500, 982],
    <num>[2528, 1047], <num>[2554, 1112], <num>[2577, 1178],
  ], w: 2882, h: 3230),
  const TrackDef('Cobra', 'Long · Medium', 43, <List<num>>[
    <num>[715, 2604], <num>[730, 2536], <num>[747, 2468], <num>[761, 2399], <num>[769, 2330],
    <num>[747, 2265], <num>[687, 2231], <num>[620, 2210], <num>[553, 2189], <num>[488, 2164],
    <num>[426, 2132], <num>[367, 2094], <num>[314, 2049], <num>[268, 1996], <num>[231, 1937],
    <num>[205, 1872], <num>[192, 1803], <num>[192, 1733], <num>[206, 1665], <num>[232, 1600],
    <num>[269, 1541], <num>[315, 1488], <num>[367, 1441], <num>[423, 1399], <num>[480, 1358],
    <num>[533, 1313], <num>[575, 1257], <num>[598, 1192], <num>[607, 1122], <num>[610, 1052],
    <num>[610, 982], <num>[610, 912], <num>[610, 843], <num>[612, 773], <num>[616, 703],
    <num>[623, 633], <num>[633, 564], <num>[647, 495], <num>[666, 428], <num>[692, 363],
    <num>[727, 302], <num>[772, 249], <num>[829, 210], <num>[896, 191], <num>[966, 195],
    <num>[1032, 217], <num>[1094, 249], <num>[1153, 288], <num>[1209, 330], <num>[1264, 372],
    <num>[1320, 414], <num>[1379, 451], <num>[1442, 483], <num>[1506, 510], <num>[1571, 535],
    <num>[1635, 565], <num>[1694, 603], <num>[1746, 649], <num>[1790, 703], <num>[1828, 762],
    <num>[1859, 825], <num>[1886, 889], <num>[1909, 955], <num>[1931, 1022], <num>[1953, 1088],
    <num>[1975, 1155], <num>[2000, 1220], <num>[2027, 1285], <num>[2055, 1348], <num>[2084, 1412],
    <num>[2111, 1477], <num>[2133, 1543], <num>[2150, 1611], <num>[2160, 1680], <num>[2162, 1750],
    <num>[2154, 1820], <num>[2137, 1887], <num>[2111, 1952], <num>[2076, 2013], <num>[2034, 2069],
    <num>[1986, 2120], <num>[1933, 2166], <num>[1878, 2209], <num>[1825, 2254], <num>[1782, 2309],
    <num>[1763, 2376], <num>[1763, 2446], <num>[1770, 2515], <num>[1779, 2585], <num>[1789, 2654],
    <num>[1797, 2723], <num>[1805, 2793], <num>[1810, 2863], <num>[1813, 2933], <num>[1813, 3003],
    <num>[1810, 3072], <num>[1804, 3142], <num>[1793, 3211], <num>[1778, 3280], <num>[1758, 3347],
    <num>[1731, 3411], <num>[1697, 3472], <num>[1655, 3528], <num>[1604, 3576], <num>[1546, 3615],
    <num>[1482, 3644], <num>[1416, 3664], <num>[1347, 3679], <num>[1278, 3690], <num>[1209, 3699],
    <num>[1139, 3705], <num>[1069, 3707], <num>[999, 3702], <num>[932, 3685], <num>[869, 3655],
    <num>[814, 3611], <num>[769, 3558], <num>[733, 3498], <num>[706, 3433], <num>[686, 3366],
    <num>[671, 3298], <num>[661, 3229], <num>[656, 3159], <num>[654, 3089], <num>[655, 3019],
    <num>[660, 2949], <num>[666, 2879], <num>[676, 2810], <num>[687, 2741], <num>[700, 2672],
  ], w: 2352, h: 3897),
  const TrackDef('Grand Prix', 'Long · Medium', 44, <List<num>>[
    <num>[914, 191], <num>[989, 191], <num>[1065, 191], <num>[1140, 191], <num>[1215, 191],
    <num>[1291, 191], <num>[1366, 191], <num>[1441, 191], <num>[1516, 191], <num>[1592, 191],
    <num>[1667, 191], <num>[1742, 191], <num>[1816, 200], <num>[1877, 244], <num>[1905, 312],
    <num>[1908, 387], <num>[1908, 462], <num>[1908, 538], <num>[1908, 613], <num>[1908, 688],
    <num>[1889, 759], <num>[1823, 791], <num>[1748, 791], <num>[1672, 791], <num>[1597, 791],
    <num>[1530, 762], <num>[1508, 692], <num>[1508, 617], <num>[1500, 543], <num>[1446, 494],
    <num>[1371, 491], <num>[1296, 491], <num>[1221, 491], <num>[1146, 491], <num>[1070, 491],
    <num>[995, 491], <num>[920, 491], <num>[847, 505], <num>[809, 567], <num>[808, 642],
    <num>[808, 717], <num>[808, 792], <num>[808, 868], <num>[808, 943], <num>[808, 1018],
    <num>[808, 1093], <num>[808, 1169], <num>[808, 1244], <num>[808, 1319], <num>[808, 1394],
    <num>[808, 1470], <num>[808, 1545], <num>[793, 1618], <num>[743, 1672], <num>[671, 1691],
    <num>[596, 1691], <num>[521, 1688], <num>[454, 1658], <num>[414, 1596], <num>[408, 1521],
    <num>[406, 1446], <num>[379, 1378], <num>[319, 1332], <num>[257, 1290], <num>[202, 1239],
    <num>[192, 1167], <num>[234, 1107], <num>[297, 1065], <num>[359, 1022], <num>[402, 962],
    <num>[408, 888], <num>[408, 812], <num>[408, 737], <num>[408, 662], <num>[408, 587],
    <num>[408, 511], <num>[408, 436], <num>[408, 361], <num>[426, 288], <num>[472, 230],
    <num>[538, 197], <num>[613, 191], <num>[688, 191], <num>[764, 191], <num>[839, 191],
  ], w: 2099, h: 1882),
  const TrackDef('Mountain Pass', 'Long · Hard', 45, <List<num>>[
    <num>[1364, 837], <num>[1383, 904], <num>[1402, 972], <num>[1423, 1039], <num>[1451, 1103],
    <num>[1504, 1145], <num>[1572, 1129], <num>[1635, 1098], <num>[1698, 1066], <num>[1762, 1037],
    <num>[1827, 1012], <num>[1895, 993], <num>[1964, 982], <num>[2034, 980], <num>[2104, 990],
    <num>[2170, 1013], <num>[2229, 1051], <num>[2277, 1102], <num>[2313, 1162], <num>[2335, 1229],
    <num>[2345, 1298], <num>[2345, 1368], <num>[2337, 1438], <num>[2322, 1507], <num>[2301, 1574],
    <num>[2276, 1640], <num>[2249, 1704], <num>[2220, 1768], <num>[2192, 1833], <num>[2168, 1899],
    <num>[2154, 1967], <num>[2154, 2038], <num>[2164, 2107], <num>[2181, 2175], <num>[2199, 2243],
    <num>[2216, 2311], <num>[2229, 2380], <num>[2236, 2450], <num>[2233, 2520], <num>[2218, 2589],
    <num>[2185, 2650], <num>[2134, 2698], <num>[2069, 2726], <num>[2000, 2734], <num>[1930, 2729],
    <num>[1861, 2714], <num>[1795, 2692], <num>[1729, 2667], <num>[1662, 2645], <num>[1595, 2651],
    <num>[1561, 2712], <num>[1547, 2781], <num>[1537, 2850], <num>[1527, 2920], <num>[1516, 2989],
    <num>[1503, 3058], <num>[1488, 3127], <num>[1470, 3195], <num>[1448, 3261], <num>[1420, 3326],
    <num>[1386, 3387], <num>[1342, 3441], <num>[1285, 3481], <num>[1216, 3491], <num>[1151, 3465],
    <num>[1098, 3420], <num>[1054, 3365], <num>[1016, 3306], <num>[981, 3245], <num>[948, 3183],
    <num>[912, 3122], <num>[871, 3066], <num>[817, 3020], <num>[753, 2992], <num>[686, 2974],
    <num>[618, 2953], <num>[556, 2921], <num>[505, 2873], <num>[470, 2813], <num>[450, 2745],
    <num>[444, 2676], <num>[448, 2605], <num>[458, 2536], <num>[474, 2468], <num>[493, 2400],
    <num>[514, 2333], <num>[534, 2266], <num>[547, 2197], <num>[540, 2127], <num>[506, 2066],
    <num>[458, 2015], <num>[408, 1966], <num>[358, 1916], <num>[311, 1864], <num>[268, 1808],
    <num>[232, 1748], <num>[206, 1683], <num>[191, 1614], <num>[193, 1544], <num>[215, 1478],
    <num>[255, 1420], <num>[309, 1376], <num>[371, 1343], <num>[438, 1321], <num>[506, 1307],
    <num>[575, 1295], <num>[644, 1279], <num>[700, 1238], <num>[721, 1172], <num>[723, 1102],
    <num>[720, 1032], <num>[715, 962], <num>[710, 892], <num>[706, 822], <num>[704, 751],
    <num>[704, 681], <num>[708, 611], <num>[714, 541], <num>[724, 472], <num>[740, 403],
    <num>[763, 337], <num>[796, 275], <num>[842, 222], <num>[905, 192], <num>[974, 196],
    <num>[1037, 228], <num>[1090, 273], <num>[1136, 326], <num>[1176, 384], <num>[1212, 445],
    <num>[1243, 507], <num>[1272, 571], <num>[1298, 637], <num>[1322, 703], <num>[1343, 770],
  ], w: 2536, h: 3682),
  const TrackDef('Serpentine', 'Long · Hard', 46, <List<num>>[
    <num>[644, 191], <num>[720, 191], <num>[795, 191], <num>[870, 191], <num>[945, 191],
    <num>[1020, 191], <num>[1096, 191], <num>[1171, 191], <num>[1246, 191], <num>[1321, 194],
    <num>[1379, 237], <num>[1392, 310], <num>[1392, 385], <num>[1372, 456], <num>[1308, 490],
    <num>[1233, 491], <num>[1158, 491], <num>[1082, 491], <num>[1007, 491], <num>[932, 491],
    <num>[857, 491], <num>[782, 491], <num>[707, 491], <num>[631, 491], <num>[556, 495],
    <num>[501, 543], <num>[492, 616], <num>[492, 691], <num>[515, 760], <num>[581, 791],
    <num>[657, 791], <num>[732, 791], <num>[807, 791], <num>[882, 791], <num>[957, 791],
    <num>[1032, 791], <num>[1108, 791], <num>[1183, 791], <num>[1258, 791], <num>[1332, 797],
    <num>[1384, 848], <num>[1392, 922], <num>[1392, 997], <num>[1364, 1065], <num>[1296, 1091],
    <num>[1221, 1091], <num>[1146, 1091], <num>[1070, 1091], <num>[995, 1091], <num>[920, 1091],
    <num>[845, 1091], <num>[770, 1091], <num>[694, 1091], <num>[619, 1091], <num>[545, 1100],
    <num>[496, 1153], <num>[492, 1228], <num>[492, 1303], <num>[524, 1369], <num>[593, 1391],
    <num>[669, 1391], <num>[744, 1391], <num>[819, 1391], <num>[894, 1391], <num>[969, 1391],
    <num>[1044, 1391], <num>[1120, 1391], <num>[1195, 1391], <num>[1270, 1391], <num>[1343, 1403],
    <num>[1388, 1459], <num>[1392, 1534], <num>[1390, 1609], <num>[1355, 1673], <num>[1284, 1691],
    <num>[1209, 1691], <num>[1133, 1691], <num>[1058, 1691], <num>[983, 1691], <num>[908, 1691],
    <num>[833, 1691], <num>[758, 1691], <num>[682, 1691], <num>[607, 1691], <num>[532, 1691],
    <num>[457, 1691], <num>[382, 1691], <num>[307, 1689], <num>[239, 1660], <num>[198, 1599],
    <num>[192, 1524], <num>[192, 1449], <num>[192, 1374], <num>[192, 1298], <num>[192, 1223],
    <num>[192, 1148], <num>[192, 1073], <num>[192, 998], <num>[192, 923], <num>[192, 847],
    <num>[192, 772], <num>[192, 697], <num>[192, 622], <num>[192, 547], <num>[192, 472],
    <num>[192, 396], <num>[192, 321], <num>[214, 250], <num>[270, 203], <num>[344, 191],
    <num>[419, 191], <num>[494, 191], <num>[569, 191],
  ], w: 1584, h: 1883),
  const TrackDef('Mud Bowl', 'Medium · Hard', 47, <List<num>>[
    <num>[1512, 730], <num>[1491, 797], <num>[1469, 864], <num>[1451, 931], <num>[1449, 1001],
    <num>[1480, 1063], <num>[1526, 1116], <num>[1567, 1172], <num>[1595, 1237], <num>[1600, 1306],
    <num>[1579, 1372], <num>[1537, 1428], <num>[1485, 1476], <num>[1436, 1525], <num>[1412, 1590],
    <num>[1416, 1660], <num>[1429, 1729], <num>[1443, 1798], <num>[1455, 1867], <num>[1464, 1936],
    <num>[1468, 2006], <num>[1468, 2076], <num>[1460, 2146], <num>[1442, 2214], <num>[1410, 2276],
    <num>[1358, 2321], <num>[1289, 2332], <num>[1223, 2310], <num>[1166, 2270], <num>[1117, 2220],
    <num>[1073, 2165], <num>[1035, 2106], <num>[1001, 2045], <num>[970, 1982], <num>[941, 1918],
    <num>[913, 1854], <num>[876, 1795], <num>[812, 1789], <num>[754, 1829], <num>[697, 1869],
    <num>[636, 1903], <num>[570, 1925], <num>[500, 1927], <num>[437, 1897], <num>[396, 1841],
    <num>[374, 1775], <num>[365, 1705], <num>[363, 1635], <num>[362, 1565], <num>[355, 1495],
    <num>[336, 1428], <num>[305, 1365], <num>[271, 1304], <num>[239, 1242], <num>[213, 1177],
    <num>[196, 1109], <num>[190, 1039], <num>[196, 969], <num>[213, 901], <num>[240, 837],
    <num>[275, 776], <num>[317, 720], <num>[364, 668], <num>[418, 623], <num>[479, 589],
    <num>[547, 571], <num>[617, 574], <num>[684, 593], <num>[746, 626], <num>[804, 664],
    <num>[865, 699], <num>[927, 679], <num>[966, 621], <num>[1001, 560], <num>[1036, 500],
    <num>[1074, 440], <num>[1115, 383], <num>[1160, 329], <num>[1209, 280], <num>[1264, 237],
    <num>[1326, 204], <num>[1395, 190], <num>[1462, 206], <num>[1513, 253], <num>[1543, 316],
    <num>[1557, 385], <num>[1561, 455], <num>[1557, 525], <num>[1546, 594], <num>[1531, 663],
  ], w: 1792, h: 2523),
  const TrackDef('Endurance', 'Epic · Medium', 48, <List<num>>[
    <num>[913, 1532], <num>[897, 1464], <num>[882, 1396], <num>[869, 1328], <num>[856, 1259],
    <num>[846, 1190], <num>[838, 1120], <num>[831, 1051], <num>[827, 981], <num>[825, 911],
    <num>[827, 841], <num>[831, 772], <num>[839, 702], <num>[850, 633], <num>[866, 565],
    <num>[888, 499], <num>[915, 435], <num>[949, 373], <num>[990, 317], <num>[1040, 268],
    <num>[1097, 229], <num>[1162, 203], <num>[1231, 191], <num>[1300, 193], <num>[1368, 209],
    <num>[1433, 235], <num>[1494, 270], <num>[1550, 311], <num>[1602, 357], <num>[1652, 407],
    <num>[1698, 459], <num>[1742, 513], <num>[1785, 569], <num>[1827, 625], <num>[1870, 680],
    <num>[1915, 733], <num>[1965, 782], <num>[2022, 821], <num>[2087, 847], <num>[2156, 860],
    <num>[2225, 869], <num>[2294, 881], <num>[2359, 906], <num>[2416, 946], <num>[2458, 1002],
    <num>[2486, 1066], <num>[2501, 1134], <num>[2508, 1203], <num>[2507, 1273], <num>[2501, 1343],
    <num>[2490, 1412], <num>[2476, 1480], <num>[2458, 1548], <num>[2439, 1615], <num>[2417, 1681],
    <num>[2394, 1747], <num>[2370, 1812], <num>[2346, 1878], <num>[2326, 1945], <num>[2321, 2014],
    <num>[2363, 2067], <num>[2430, 2088], <num>[2498, 2101], <num>[2567, 2111], <num>[2636, 2122],
    <num>[2705, 2135], <num>[2773, 2149], <num>[2841, 2167], <num>[2908, 2188], <num>[2973, 2212],
    <num>[3038, 2239], <num>[3100, 2271], <num>[3160, 2306], <num>[3217, 2346], <num>[3271, 2391],
    <num>[3320, 2441], <num>[3363, 2495], <num>[3400, 2555], <num>[3427, 2619], <num>[3443, 2687],
    <num>[3448, 2757], <num>[3439, 2826], <num>[3418, 2893], <num>[3386, 2955], <num>[3345, 3011],
    <num>[3297, 3061], <num>[3243, 3106], <num>[3185, 3145], <num>[3125, 3180], <num>[3062, 3211],
    <num>[2998, 3239], <num>[2933, 3264], <num>[2868, 3290], <num>[2803, 3317], <num>[2741, 3349],
    <num>[2685, 3390], <num>[2640, 3443], <num>[2608, 3505], <num>[2586, 3571], <num>[2568, 3639],
    <num>[2550, 3706], <num>[2528, 3773], <num>[2501, 3837], <num>[2464, 3896], <num>[2414, 3945],
    <num>[2353, 3979], <num>[2285, 3995], <num>[2216, 3997], <num>[2146, 3995], <num>[2076, 3996],
    <num>[2009, 4015], <num>[1953, 4056], <num>[1908, 4110], <num>[1869, 4167], <num>[1831, 4226],
    <num>[1793, 4285], <num>[1752, 4341], <num>[1705, 4393], <num>[1650, 4436], <num>[1585, 4459],
    <num>[1516, 4449], <num>[1459, 4410], <num>[1413, 4357], <num>[1377, 4298], <num>[1346, 4235],
    <num>[1319, 4170], <num>[1295, 4105], <num>[1272, 4039], <num>[1248, 3973], <num>[1221, 3909],
    <num>[1181, 3852], <num>[1120, 3823], <num>[1051, 3833], <num>[985, 3857], <num>[922, 3886],
    <num>[858, 3914], <num>[793, 3940], <num>[726, 3962], <num>[658, 3977], <num>[589, 3984],
    <num>[519, 3980], <num>[453, 3960], <num>[393, 3923], <num>[346, 3872], <num>[312, 3811],
    <num>[289, 3745], <num>[275, 3677], <num>[267, 3608], <num>[266, 3538], <num>[267, 3468],
    <num>[272, 3398], <num>[278, 3329], <num>[284, 3259], <num>[289, 3189], <num>[293, 3120],
    <num>[292, 3050], <num>[287, 2980], <num>[276, 2911], <num>[261, 2843], <num>[243, 2775],
    <num>[225, 2708], <num>[209, 2640], <num>[196, 2571], <num>[190, 2502], <num>[192, 2432],
    <num>[204, 2363], <num>[227, 2297], <num>[260, 2236], <num>[303, 2181], <num>[354, 2133],
    <num>[411, 2092], <num>[472, 2059], <num>[537, 2032], <num>[604, 2012], <num>[672, 1995],
    <num>[740, 1983], <num>[809, 1972], <num>[878, 1959], <num>[942, 1933], <num>[977, 1874],
    <num>[976, 1805], <num>[963, 1736], <num>[947, 1668], <num>[930, 1600],
  ], w: 3638, h: 4650),
  // END NEW TRACKS
];

class Obstacle {
  final double x;
  final double y;
  final double r;
  final int kind; // 0 tree, 1 pond, 2 rock, 3 tire

  const Obstacle(this.x, this.y, this.r, this.kind);
}

// Racing-line planner tuning (used by the Expert bots).
const double kPlanLat = 370;
const double kPlanLatDrift = 690;
const double kPlanBrake = 330;
const double kPlanAccel = 180;
const double kLineMaxOff = kRoadHalf - 26;
const double kMaxSpeedPlan = 290;

class Track {
  static final Map<int, Track> _cache = <int, Track>{};

  static Track byId(int id) {
    final i = (id < 0 || id >= kTrackDefs.length) ? 0 : id;
    return _cache.putIfAbsent(i, () => Track(kTrackDefs[i]));
  }

  final TrackDef def;
  late final int count;
  late final double ds;
  late final double length;
  late final double worldW;
  late final double worldH;
  late final Float64List px;
  late final Float64List py;
  late final Float64List ang;
  late final Float64List kap;
  late final Float64List safe;
  late final Float64List lx;
  late final Float64List ly;
  late final Float64List loff;
  late final Float64List lvel;
  late final List<Obstacle> obs;

  Track(this.def) {
    _build();
  }

  static double _cr(double a, double b, double c, double d, double t) {
    final t2 = t * t;
    final t3 = t2 * t;
    return 0.5 * ((2 * b) + (-a + c) * t + (2 * a - 5 * b + 4 * c - d) * t2 + (-a + 3 * b - 3 * c + d) * t3);
  }

  void _build() {
    worldW = def.w;
    worldH = def.h;
    final c = def.ctrl;
    final n = c.length;
    final dense = <double>[];
    for (int i = 0; i < n; i++) {
      final p0 = c[(i - 1 + n) % n];
      final p1 = c[i];
      final p2 = c[(i + 1) % n];
      final p3 = c[(i + 2) % n];
      for (int k = 0; k < 24; k++) {
        final t = k / 24.0;
        dense.add(_cr(p0[0].toDouble(), p1[0].toDouble(), p2[0].toDouble(), p3[0].toDouble(), t));
        dense.add(_cr(p0[1].toDouble(), p1[1].toDouble(), p2[1].toDouble(), p3[1].toDouble(), t));
      }
    }
    final m = dense.length ~/ 2;
    final cum = List<double>.filled(m + 1, 0.0);
    for (int i = 0; i < m; i++) {
      final nj = (i + 1) % m;
      final dx = dense[2 * nj] - dense[2 * i];
      final dy = dense[2 * nj + 1] - dense[2 * i + 1];
      cum[i + 1] = cum[i] + math.sqrt(dx * dx + dy * dy);
    }
    final total = cum[m];
    final cnt = (total / kSpacing).round();
    final step = total / cnt;
    final xs = Float64List(cnt);
    final ys = Float64List(cnt);
    int w = 0;
    for (int i = 0; i < cnt; i++) {
      final target = i * step;
      while (w < m - 1 && cum[w + 1] < target) {
        w++;
      }
      final seg = cum[w + 1] - cum[w];
      final f = seg == 0 ? 0.0 : (target - cum[w]) / seg;
      final a = w;
      final b = (w + 1) % m;
      xs[i] = dense[2 * a] + (dense[2 * b] - dense[2 * a]) * f;
      ys[i] = dense[2 * a + 1] + (dense[2 * b + 1] - dense[2 * a + 1]) * f;
    }
    final an = Float64List(cnt);
    for (int i = 0; i < cnt; i++) {
      final a = (i - 1 + cnt) % cnt;
      final b = (i + 1) % cnt;
      an[i] = math.atan2(ys[b] - ys[a], xs[b] - xs[a]);
    }
    final kp = Float64List(cnt);
    for (int i = 0; i < cnt; i++) {
      final a = an[(i - 3 + cnt) % cnt];
      final b = an[(i + 3) % cnt];
      kp[i] = wrapPi(b - a).abs() / (6 * step);
    }
    final ks = Float64List(cnt);
    for (int i = 0; i < cnt; i++) {
      double s = 0;
      for (int o = -2; o <= 2; o++) {
        s += kp[(i + o + cnt) % cnt];
      }
      ks[i] = s / 5;
    }
    final corner = Float64List(cnt);
    for (int i = 0; i < cnt; i++) {
      final v = 2.0 / math.max(ks[i], 1e-4);
      corner[i] = math.max(150.0, math.min(1000.0, v));
    }
    final sf = Float64List(cnt);
    for (int i = 0; i < cnt; i++) {
      double v = 1e9;
      for (int o = 0; o < 16; o++) {
        v = math.min(v, corner[(i + o) % cnt]);
      }
      sf[i] = v;
    }
    count = cnt;
    ds = step;
    length = step * cnt;
    px = xs;
    py = ys;
    ang = an;
    kap = ks;
    safe = sf;
    _buildLine();
    obs = _makeObstacles();
  }

  /// Racing line: an elastic band pulled tight inside the road, plus a
  /// speed profile (brake before corners, accelerate after) used by the
  /// Expert bots.
  void _buildLine() {
    final n = count;
    final off = Float64List(n);
    final qx = Float64List(n);
    final qy = Float64List(n);
    for (int i = 0; i < n; i++) {
      qx[i] = px[i];
      qy[i] = py[i];
    }
    const int k = 5;
    for (int it = 0; it < 140; it++) {
      for (int i = 0; i < n; i++) {
        final a = (i - k + n) % n;
        final b = (i + k) % n;
        final mx = 0.5 * (qx[a] + qx[b]);
        final my = 0.5 * (qy[a] + qy[b]);
        final nx = -math.sin(ang[i]);
        final ny = math.cos(ang[i]);
        double d = (mx - px[i]) * nx + (my - py[i]) * ny;
        if (d > kLineMaxOff) {
          d = kLineMaxOff;
        } else if (d < -kLineMaxOff) {
          d = -kLineMaxOff;
        }
        off[i] += (d - off[i]) * 0.5;
        qx[i] = px[i] + nx * off[i];
        qy[i] = py[i] + ny * off[i];
      }
    }
    final seg = Float64List(n);
    for (int i = 0; i < n; i++) {
      final j = (i + 1) % n;
      final dx = qx[j] - qx[i];
      final dy = qy[j] - qy[i];
      seg[i] = math.sqrt(dx * dx + dy * dy);
    }
    final lh = Float64List(n);
    for (int i = 0; i < n; i++) {
      final a = (i - 1 + n) % n;
      final b = (i + 1) % n;
      lh[i] = math.atan2(qy[b] - qy[a], qx[b] - qx[a]);
    }
    final kk = Float64List(n);
    for (int i = 0; i < n; i++) {
      final a = (i - 3 + n) % n;
      final b = (i + 3) % n;
      double arc = 0;
      for (int o = 0; o < 6; o++) {
        arc += seg[(a + o) % n];
      }
      kk[i] = wrapPi(lh[b] - lh[a]).abs() / math.max(arc, 1.0);
    }
    final v = Float64List(n);
    for (int i = 0; i < n; i++) {
      double s = 0;
      for (int o = -2; o <= 2; o++) {
        s += kk[(i + o + n) % n];
      }
      final kv = math.max(s / 5, 1e-4);
      // tighter corners are taken in a drift, which allows a higher cornering speed
      final tight = ((kv - 1 / 200.0) / (1 / 110.0 - 1 / 200.0)).clamp(0.0, 1.0).toDouble();
      final lat = kPlanLat + (kPlanLatDrift - kPlanLat) * tight;
      v[i] = math.max(110.0, math.min(kMaxSpeedPlan, math.sqrt(lat / kv)));
    }
    for (int pass = 0; pass < 3; pass++) {
      for (int i = n - 1; i >= 0; i--) {
        final j = (i + 1) % n;
        v[i] = math.min(v[i], math.sqrt(v[j] * v[j] + 2 * kPlanBrake * seg[i]));
      }
    }
    for (int pass = 0; pass < 3; pass++) {
      for (int i = 0; i < n; i++) {
        final j = (i - 1 + n) % n;
        v[i] = math.min(v[i], math.sqrt(v[j] * v[j] + 2 * kPlanAccel * seg[j]));
      }
    }
    lx = qx;
    ly = qy;
    loff = off;
    lvel = v;
  }

  double _distToCenter(double x, double y) {
    double best = 1e18;
    for (int i = 0; i < count; i++) {
      final dx = x - px[i];
      final dy = y - py[i];
      final d = dx * dx + dy * dy;
      if (d < best) {
        best = d;
      }
    }
    return math.sqrt(best);
  }

  List<Obstacle> _makeObstacles() {
    final rnd = math.Random(def.seed);
    final list = <Obstacle>[];
    final start = (count * 0.06).round();
    const double off = kRoadHalf + kCurb + 15;
    for (int k = 0; k < 10; k++) {
      final i = (start + k * 2) % count;
      final a = ang[i];
      list.add(Obstacle(px[i] - math.sin(a) * off, py[i] + math.cos(a) * off, 11, 3));
    }
    if (worldW * worldH > 1.5e6) {
      // big world: keep the scenery close to the road where it can be seen
      final target = math.min(170, math.max(60, (length / 70).round()));
      final maxTries = target * 40;
      int tries = 0;
      while (list.length < target && tries < maxTries) {
        tries++;
        final roll = rnd.nextInt(10);
        final kind = roll < 2 ? 1 : (roll < 3 ? 2 : 0);
        final r = kind == 1 ? 44.0 : (kind == 2 ? 17.0 : 27.0);
        final i = rnd.nextInt(count);
        final side = rnd.nextBool() ? 1.0 : -1.0;
        final dist = kRoadHalf + kCurb + r + 12 + rnd.nextDouble() * 260;
        final x = px[i] - math.sin(ang[i]) * dist * side;
        final y = py[i] + math.cos(ang[i]) * dist * side;
        if (x < r + 12 || y < r + 12 || x > worldW - r - 12 || y > worldH - r - 12) {
          continue;
        }
        if (_distToCenter(x, y) < kRoadHalf + kCurb + r + 10) {
          continue;
        }
        bool ok = true;
        for (final o in list) {
          final dx = o.x - x;
          final dy = o.y - y;
          final need = o.r + r + 16;
          if (dx * dx + dy * dy < need * need) {
            ok = false;
            break;
          }
        }
        if (ok) {
          list.add(Obstacle(x, y, r, kind));
        }
      }
      return list;
    }
    final target = math.min(95, math.max(30, (30 * (worldW * worldH) / (720.0 * 1440.0)).round()));
    final maxTries = target * 40;
    int tries = 0;
    while (list.length < target && tries < maxTries) {
      tries++;
      final roll = rnd.nextInt(10);
      final kind = roll < 2 ? 1 : (roll < 3 ? 2 : 0);
      final r = kind == 1 ? 44.0 : (kind == 2 ? 17.0 : 27.0);
      final x = r + 12 + rnd.nextDouble() * (worldW - 2 * r - 24);
      final y = r + 12 + rnd.nextDouble() * (worldH - 2 * r - 24);
      if (_distToCenter(x, y) < kRoadHalf + kCurb + r + 10) {
        continue;
      }
      bool ok = true;
      for (final o in list) {
        final dx = o.x - x;
        final dy = o.y - y;
        final need = o.r + r + 16;
        if (dx * dx + dy * dy < need * need) {
          ok = false;
          break;
        }
      }
      if (ok) {
        list.add(Obstacle(x, y, r, kind));
      }
    }
    return list;
  }
}
