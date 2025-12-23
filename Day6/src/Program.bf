using System;
using System.Collections;
using System.Diagnostics;
using System.IO;

namespace AoC2025.Day6;

enum Op
{
    case Add;
    case Mult;

    public static Result<Op> Parse(StringView input)
    {
        switch (input)
        {
        case "+": return .Add;
        case "*": return .Mult;
        default: return .Err;
        }
    }
}

class Program
{
    static void Part1(StringView input)
    {
        let numbers = scope List<List<uint64>>(4);
        let ops = scope List<Op>(1000);
        for (let line in input.Split('\n'))
        {
            let row = scope:: List<uint64>(1000);
            for (let token in line.Split(' ', StringSplitOptions.RemoveEmptyEntries))
            {
                if (uint64.Parse(token) case .Ok(let n))
                    row.Add(n);
                else
                    ops.Add(.Parse(token));
            }
            if (!row.IsEmpty)
                numbers.Add(row);
        }

        uint64 total = 0;
        for (let i < ops.Count)
        {
            uint64 acc;
            switch (ops[i])
            {
            case .Add: acc = 0;
            case .Mult: acc = 1;
            }
            for (let row in numbers)
            {
                switch (ops[i])
                {
                    case .Add: acc += row[i];
                    case .Mult: acc *= row[i];
                }
            }
            total += acc;
        }
        Console.WriteLine(total);
    }

    static void Part2(StringView input)
    {
        let lines = scope List<StringView>(5);
        for (let line in input.Split('\n'))
            lines.Add(line);
        let ops_line = lines.PopBack();
        uint64 total = 0;
        let stack = scope List<uint64>();
        for (let i in (0 ..< ops_line.Length).Reversed)
        {
            let buf = scope String(lines.Count);
            for (let j in 0 ..< lines.Count)
                buf.Append(lines[j][i]);
            buf.Trim();
            if (uint64.Parse(buf) case .Ok(let m))
                stack.Add(m);
            else
                continue;
            if (Op.Parse(ops_line.Substring(i, 1)) case .Ok(let op))
            {
                switch (op)
                {
                case .Add:
                    uint64 acc = 0;
                    for (let n in stack)
                        acc += n;
                    total += acc;
                case .Mult:
                    uint64 acc = 1;
                    for (let n in stack)
                        acc *= n;
                    total += acc;
                }
                stack.Clear();
            }
        }
        Console.WriteLine(total);
    }

    static void Main(String[] args)
    {
        let input = new String();
        defer delete input;
        Runtime.Assert(Console.In.ReadToEnd(input) case .Ok);
        input.TrimEnd('\n');
        Part1(input);
        Part2(input);
    }
}
