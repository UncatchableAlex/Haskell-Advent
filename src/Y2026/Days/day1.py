f = open("src/Y2026/inputs/day1.txt", "r")
hist = {}
for line in f.readlines():
    hist[int(line)] = hist[int(line)] + 1 if int(line) in hist else 1

hs = sorted(hist.items(), key=lambda x: x[1])
print(hs[0][0] * hs[1][0] * hs[2][0], hs[-1][0] * hs[-2][0] * hs[-3][0])
