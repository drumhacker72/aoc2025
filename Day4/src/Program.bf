using System;
using System.Collections;
using System.Diagnostics;
using System.IO;

namespace AoC2025.Day4;

struct Grid : this(List<String> rows)
{
    public int Width
    {
        get
        {
            return rows[0].Length;
        }
    }

    public int Height
    {
        get
        {
            return rows.Count;
        }
    }

    public bool At(int x, int y)
    {
        if (y < 0 || y >= Height
            || x < 0 || x >= Width)
            return false;
        return rows[y][x] == '@';
    }

    public void Clear(int x, int y)
    {
        rows[y][x] = '.';
    }
}

class Program
{
    static int NumAdjacentsFull(Grid grid, int x, int y)
    {
        int count = 0;
        for (let dx in -1 ... 1)
        {
            for (let dy in -1 ... 1)
            {
                if ((dx != 0 || dy != 0) && grid.At(x+dx, y+dy))
                    ++count;
            }
        }
        return count;
    }

    static void Main(String[] args)
    {
        let rows = scope List<String>(140);
        for (let line in Console.In.Lines)
            rows.Add(new String(line));
        let grid = Grid(rows);

        var num_accessible = 0;
        for (let x in 0 ..< grid.Width)
        {
            for (let y in 0 ..< grid.Height)
            {
                if (grid.At(x, y) && NumAdjacentsFull(grid, x, y) < 4)
                    ++num_accessible;
            }
        }
        Console.WriteLine(num_accessible);

        bool changed;
        var num_removals = 0;
        repeat
        {
            changed = false;
            for (let x in 0 ..< grid.Width)
            {
                for (let y in 0 ..< grid.Height)
                {
                    if (grid.At(x, y) && NumAdjacentsFull(grid, x, y) < 4)
                    {
                        grid.Clear(x, y);
                        ++num_removals;
                        changed = true;
                    }
                }
            }
        }
        while (changed);
        Console.WriteLine(num_removals);

        for (let row in rows)
            delete row;
    }
}
