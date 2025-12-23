using System;
using System.Collections;
using System.Diagnostics;
using System.IO;

namespace AoC2025.Day8;

struct Vec3 : this(int64 x, int64 y, int64 z)
{
    public int64 DistSq(Vec3 other)
    {
        let dx = this.x - other.x;
        let dy = this.y - other.y;
        let dz = this.z - other.z;
        return dx*dx + dy*dy + dz*dz;
    }

    public static Result<Vec3> Parse(StringView input)
    {
        var e = input.Split(',', 3);
        let x = int64.Parse(e.GetNext());
        let y = int64.Parse(e.GetNext());
        let z = int64.Parse(e.GetNext());
        e.Dispose();
        return .Ok(.(x, y, z));
    }
}

struct Pair : this(int a, int b, int64 dsq)
{
    public static int Compare(Pair x, Pair y)
    {
        return y.dsq <=> x.dsq;
    }
}

class Program
{
    static void Main(String[] args)
    {
        let boxes = scope List<Vec3>(1000);
        for (let line in Console.In.Lines)
            boxes.Add(.Parse(line));

        let heap = scope BinaryHeap<Pair>(1000*999/2, new => Pair.Compare);
        for (let a in 0 ..< boxes.Count)
        {
            for (let b in (a+1) ..< boxes.Count)
            {
                heap.Add(.(a, b, boxes[a].DistSq(boxes[b])));
            }
        }

        let circuits = scope List<List<int>>(1000);
        let box_circuits = scope List<int>(1000);
        for (let i in 0 ..< boxes.Count)
        {
            let c = scope:: List<int>();
            c.Add(i);
            circuits.Add(c);
            box_circuits.Add(i);
        }

        for (let pair_num in 0 ..< 1000)
        {
            let p = heap.Pop();
            let ca = box_circuits[p.a];
            let cb = box_circuits[p.b];
            if (ca == cb)
                continue;
            for (let i in circuits[cb])
                box_circuits[i] = ca;
            circuits[ca].AddRange(circuits[cb]);
            circuits[cb].Clear();
        }

        let heap2 = scope BinaryHeap<int>(1000, new (a, b) => a <=> b);
        for (let c in circuits)
            heap2.Add(c.Count);

        int64 r = heap2.Pop();
        r *= heap2.Pop();
        r *= heap2.Pop();
        Console.WriteLine(r);

        while (heap.Size != 0)
        {
            let p = heap.Pop();
            let ca = box_circuits[p.a];
            let cb = box_circuits[p.b];
            if (ca != cb)
            {
                for (let i in circuits[cb])
                    box_circuits[i] = ca;
                circuits[ca].AddRange(circuits[cb]);
                circuits[cb].Clear();

                if (circuits[ca].Count == boxes.Count)
                {
                    Console.WriteLine(boxes[p.a].x * boxes[p.b].x);
                    break;
                }
            }
        }
    }
}
