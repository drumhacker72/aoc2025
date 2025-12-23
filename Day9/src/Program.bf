using System;
using System.Collections;
using System.Diagnostics;
using System.IO;

namespace AoC2025.Day9;

struct Vec2 : this(int x, int y)
{
    public int64 RectArea(Vec2 other)
    {
        let dx = (int64)this.x - (int64)other.x;
        let dy = (int64)this.y - (int64)other.y;
        return (Math.Abs(dx) + 1) * (Math.Abs(dy) + 1);
    }

    public static Result<Vec2> Parse(StringView input)
    {
        let pos = input.IndexOf(',');
        if (pos < 0) return .Err;
        let x = int.Parse(input[..< pos]);
        let y = int.Parse(input[(pos+1) ...]);
        return .Ok(.(x, y));
    }
}

struct Extent
{
    public int first;
    public int last;

    public this(int a, int b)
    {
        this.first = Math.Min(a, b);
        this.last = Math.Max(a, b);
    }

    public bool Contains(int n)
    {
        return first <= n && n <= last;
    }

    public bool HasEnd(int n)
    {
        return first == n || last == n;
    }

    public bool HasInside(int n)
    {
        return first < n && n < last;
    }

    public override void ToString(String outString)
    {
        outString.AppendF($"({first}, {last})");
    }
}

struct Edge
{
    public int coord;
    public Extent extent;
    public enum { Unknown, Leading, Falling } type;

    public this(int coord, Extent extent)
    {
        this.coord = coord;
        this.extent = extent;
        this.type = .Unknown;
    }

    public override void ToString(String outString)
    {
        outString.AppendF($"{coord} {extent} {type}");
    }
}

class Program
{
    static Result<void> Analyze(int coord, List<Edge> edges)
    {
        var fill = false;
        for (var e in ref edges)
        {
            if (!e.extent.Contains(coord))
                continue;
            switch (e.type)
            {
            case .Leading:
                fill = true;
            case .Falling:
                fill = false;
            case .Unknown:
                if (e.extent.HasInside(coord))
                {
                    if (!fill)
                        e.type = .Leading;
                    else
                        e.type = .Falling;
                    fill = !fill;
                }
                else
                    return .Err;
            }
        }
        Debug.Assert(!fill);
        return .Ok;
    }

    static int64 FindMax(List<Edge> vs, int i, int ystart, int dy)
    {
        int64 max = 0;
        let v = vs[i];
        let x = v.coord;
        int di;
        switch (v.type)
        {
        case .Leading: di=1;
        case .Falling: di=-1;
        case .Unknown: Runtime.FatalError();
        }
        int lbound = 0;
        int ubound = 99999;
        var y = ystart;
        while (v.extent.Contains(y))
        {
            var i2 = i+di;
            while (0 <= i2 && i2 < vs.Count && !vs[i2].extent.Contains(y))
                i2 += di;
            Debug.Assert(0 <= i2 && i2 < vs.Count);
            let v2 = vs[i2];
            let x2 = v2.coord;
            if (lbound <= x2 && x2 <= ubound)
            {
                switch (v.type)
                {
                case .Leading: ubound = x2;
                case .Falling: lbound = x2;
                case .Unknown: Runtime.FatalError();
                }
                if (v2.extent.HasEnd(y))
                    max = Math.Max(max, Vec2(x, ystart).RectArea(.(x2, y)));
            }
            y += dy;
        }
        return max;
    }

    static void Main(String[] args)
    {
        let tiles = scope List<Vec2>(496);
        for (let line in Console.In.Lines)
            tiles.Add(.Parse(line));
        int64 max = 0;
        for (let i in 0 ..< (tiles.Count-1))
        {
            for (let j in (i+1) ..< tiles.Count)
            {
                max = Math.Max(max, tiles[i].RectArea(tiles[j]));
            }
        }
        Console.WriteLine(max);

        int width = 0;
        int height = 0;
        for (let tile in tiles)
        {
            width = Math.Max(width, tile.x+1);
            height = Math.Max(height, tile.y+1);
        }
        ++width; ++height;

        let hs = scope List<Edge>();
        let vs = scope List<Edge>();
        for (let i in 0 ..< tiles.Count)
        {
            let j = (i+1) % tiles.Count;
            let a = tiles[i];
            let b = tiles[j];
            if (a.x == b.x)
                vs.Add(.(a.x, .(a.y, b.y)));
            else if (a.y == b.y)
                hs.Add(.(a.y, .(a.x, b.x)));
            else Runtime.FatalError("unexpected grid");
        }
        hs.Sort((a, b) => a.coord <=> b.coord);
        vs.Sort((a, b) => a.coord <=> b.coord);

        for (let x in 0 ..< width)
            Analyze(x, hs).IgnoreError();
        for (let y in 0 ..< height)
            Analyze(y, vs).IgnoreError();

        max = 0;
        for (let i in 0 ..< vs.Count)
        {
            let ex = vs[i].extent;
            max = Math.Max(max, FindMax(vs, i, ex.first, 1));
            max = Math.Max(max, FindMax(vs, i, ex.last, -1));
        }
        for (let i in 0 ..< hs.Count)
        {
            let ex = hs[i].extent;
            max = Math.Max(max, FindMax(hs, i, ex.first, 1));
            max = Math.Max(max, FindMax(hs, i, ex.last, -1));
        }
        Console.WriteLine(max);
    }
}
