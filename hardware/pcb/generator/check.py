import pcbnew, sys, itertools
b = pcbnew.LoadBoard(sys.argv[1])
mm = pcbnew.ToMM
boxes = {}
for f in b.GetFootprints():
    bb = f.GetCourtyard(pcbnew.F_CrtYd).BBox() if f.GetCourtyard(pcbnew.F_CrtYd).OutlineCount() else f.GetBoundingBox(False)
    x0, y0, x1, y1 = mm(bb.GetX()), mm(bb.GetY()), mm(bb.GetRight()), mm(bb.GetBottom())
    boxes[f.GetReference()] = (x0, y0, x1, y1)
    flag = "" if (x0 >= 3.5 and x1 <= 86.5 and y0 >= 0.5 and y1 <= 69.5) else "  <-- OUT OF AREA"
    pads = sorted(f.Pads(), key=lambda p: int(p.GetNumber()) if p.GetNumber().isdigit() else 0)
    p1 = pads[0].GetPosition()
    print("%-4s %6.1f %6.1f %6.1f %6.1f  pad1 %.2f,%.2f%s" % (f.GetReference(), x0, y0, x1, y1, mm(p1.x), mm(p1.y), flag))
ok = {("J1", "J1W")}
for a, c in itertools.combinations(sorted(boxes), 2):
    A, B = boxes[a], boxes[c]
    if A[0] < B[2] and B[0] < A[2] and A[1] < B[3] and B[1] < A[3] and (a, c) not in ok:
        print("OVERLAP", a, c)
