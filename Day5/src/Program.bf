using System;
using System.Collections;
using System.Diagnostics;
using System.IO;

namespace AoC2025.Day5;

struct IdRange : this(uint64 first, uint64 last)
{
    public bool Contains(uint64 id)
    {
        return first <= id && id <= last;
    }

    public static Result<IdRange> Parse(StringView line)
    {
        let pos = line.IndexOf('-');
        if (pos < 0)
            return .Err;
        let first = uint64.Parse(line[..< pos]);
        let last = uint64.Parse(line[(pos+1) ...]);
        return .Ok(.(first, last));
    }
}

class Program
{
    static void Main(String[] args)
    {
        let freshRanges = scope List<IdRange>(200);
        for (let line in Console.In.Lines)
        {
            if (line.Value.IsEmpty)
                break;
            freshRanges.Add(.Parse(line));
        }
        let available = scope List<uint64>(1000);
        for (let line in Console.In.Lines)
        {
            available.Add(.Parse(line));
        }

        uint fresh_count = 0;
        for (let id in available)
        {
            var found = false;
            for (let range in freshRanges)
            {
                if (range.Contains(id))
                {
                    found = true;
                    break;
                }
            }
            if (found)
                ++fresh_count;
        }
        Console.WriteLine(fresh_count);

        bool changed;
        repeat
        {
            changed = false;
            for (let i < freshRanges.Count)
            {
                let a = freshRanges[i];
                for (let j < freshRanges.Count)
                {
                    if (i == j)
                        continue;
                    let b = freshRanges[j];
                    if (a.Contains(b.first))
                    {
                        freshRanges[i].last = Math.Max(a.last, b.last);
                        freshRanges.RemoveAtFast(j);
                        changed = true;
                        break;
                    }
                    if (a.Contains(b.last))
                    {
                        freshRanges[i].first = Math.Min(a.first, b.first);
                        freshRanges.RemoveAtFast(j);
                        changed = true;
                        break;
                    }
                }
            }
        }
        while (changed);

        uint64 full_fresh_count = 0;
        for (let range in freshRanges)
            full_fresh_count += range.last - range.first + 1;
        Console.WriteLine(full_fresh_count);
    }
}
