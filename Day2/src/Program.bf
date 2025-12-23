using System;
using System.Collections;
using System.IO;

namespace AoC2025.Day2;

struct IdRange : this(uint64 first, uint64 last)
{
    public bool Contains(uint64 test)
    {
        return first <= test && test <= last;
    }

    public static Result<IdRange> Parse(StringView input)
    {
        let hyphenPos = input.IndexOf('-');
        if (hyphenPos < 0)
            return .Err;
        let first = uint64.Parse(input[..< hyphenPos]);
        let last = uint64.Parse(input[(hyphenPos+1) ...]);
        return .Ok(.(first, last));
    }
}

class Program
{
    static Result<void> ParseInput(StringView input, List<IdRange> outValues)
    {
        for (let rangeStr in input.Split(','))
        {
            var idRange = Try!(IdRange.Parse(rangeStr));
            outValues.Add(idRange);
        }
        return .Ok;
    }

    static uint64 RepeatDigits(uint64 x)
    {
        let buf = scope String(10);
        x..ToString(buf).ToString(buf);
        return uint64.Parse(buf);
    }

    static void Run(HashSet<uint64> tests, List<IdRange> rs)
    {
        uint64 sum = 0;
        for (let test in tests)
        {
            for (let r in rs)
            {
                if (r.Contains(test))
                {
                    sum += test;
                    break;
                }
            }
        }
        Console.WriteLine(sum);
    }

    static void Main(String[] args)
    {
        let input = new String();
        defer delete input;
        Runtime.Assert(Console.In.ReadLine(input) case .Ok);
        let rs = scope List<IdRange>();
        Runtime.Assert(ParseInput(input, rs) case .Ok);

        let candidates = new HashSet<uint64>();
        defer delete candidates;
        let addl_candidates = new HashSet<uint64>();
        defer delete addl_candidates;
        for (uint32 i in 1 ... 99999)
        {
            let buf = scope String(10);
            i.ToString(buf);
            let len = buf.Length;
            i.ToString(buf);
            let test = uint64.Parse(buf);
            candidates.Add(test);
            addl_candidates.Add(test);
            while (buf.Length + len <= 10)
            {
                i.ToString(buf);
                addl_candidates.Add(uint64.Parse(buf));
            }
        }

        Run(candidates, rs);
        Run(addl_candidates, rs);
    }
}
