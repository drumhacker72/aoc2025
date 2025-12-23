using System;
using System.Collections;
using System.Diagnostics;
using System.IO;

namespace AoC2025.Day7;

class Program
{
    static Result<uint> Check(int x)
    {
        if (x >= 0) return (uint) x;
        else return .Err;
    }

    static void Main(String[] args)
    {
        let grid = scope List<String>(142);
        for (let line in Console.In.Lines)
            grid.Add(scope:: .(line));
        let width = grid[0].Length;

        uint16 split_count = 0;
        let ways = scope List<List<uint64>>();
        for (let row in grid)
        {
            let way_row = scope:: List<uint64>();
            for (let col in 0 ..< row.Length)
                way_row.Add(0);
            ways.Add(way_row);
        }

        for (let y in 0 ..< (grid.Count - 1))
        {
            let next = scope String(grid[y+1]);
            for (let x in 0 ..< width)
            {
                switch ((grid[y][x], next[x]))
                {
                case ('S', '.'):
                    grid[y+1][x] = '|';
                    ways[y+1][x] = 1;
                case ('|', '.'):
                    grid[y+1][x] = '|';
                    ways[y+1][x] += ways[y][x];
                case ('|', '^'):
                    if (x > 0)
                    {
                        grid[y+1][x-1] = '|';
                        ways[y+1][x-1] += ways[y][x];
                    }
                    if (x < width - 1)
                    {
                        grid[y+1][x+1] = '|';
                        ways[y+1][x+1] += ways[y][x];
                    }
                    ++split_count;
                case ('.', '.'), ('^', '.'), ('.', '^'):
                    //nop
                default:
                    Runtime.FatalError("logic error");
                }
            }
        }

        Console.WriteLine(split_count);
        uint64 timelines = 0;
        for (let w in ways[^1])
            timelines += w;
        Console.WriteLine(timelines);
    }
}
