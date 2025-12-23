using System;
using System.Collections;
using System.IO;

namespace AoC2025.Day1;

enum Dir
{
    case L;
    case R;

    public static Result<Dir> Parse(char8 input)
    {
        switch (input)
        {
        case 'L': return .Ok(.L);
        case 'R': return .Ok(.R);
        default: return .Err;
        }
    }
}

struct Rotation : this(Dir dir, int dist)
{
    public static Result<Rotation> Parse(StringView input)
    {
        let dir = Try!(Dir.Parse(input[0]));
        let dist = Try!(int.Parse(input[1...]));
        return .Ok(.(dir, dist));
    }
}

class Program
{
    static Result<void> ParseInput(StreamReader reader, List<Rotation> outValues)
    {
        for (let lineResult in reader.Lines)
        {
            outValues.Add(Try!(Rotation.Parse(Try!(lineResult))));
        }
        return .Ok;
    }

    static void Main(String[] args)
    {
        let rs = scope List<Rotation>(5000);
        Runtime.Assert(ParseInput(Console.In, rs) case .Ok);
        int dial = 50;
        int zeroes_landed = 0;
        int zeroes_seen = 0;
        for (let r in rs)
        {
            for (let i < r.dist)
            {
                switch (r.dir)
                {
                case .L: --dial;
                case .R: ++dial;
                }
                dial %= 100;
                if (dial == 0)
                    ++zeroes_seen;
            }
            if (dial == 0)
                ++zeroes_landed;
        }
        Console.WriteLine(zeroes_landed);
        Console.WriteLine(zeroes_seen);
    }
}
