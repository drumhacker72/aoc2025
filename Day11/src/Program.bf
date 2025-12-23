using System;
using System.Collections;
using System.Diagnostics;
using System.IO;

namespace AoC2025.Day11;

class Program
{
    static int32 Pack(StringView s)
    {
        return (int32)s[0] | ((int32)s[1] << 8) | ((int32)s[2] << 16);
    }

    static void Unpack(int32 n, String outString)
    {
        outString.Append((char8)(n & 0xff));
        outString.Append((char8)((n >> 8) & 0xff));
        outString.Append((char8)((n >> 16) & 0xff));
    }

    static Result<int32> ParseDevice(StringView str, List<int32> outConns)
    {
        var e = str.Split(' ');
        defer e.Dispose();
        let devStr = Try!(e.GetNext());
        if (devStr.Length != 4 || devStr[^1] != ':') return .Err;
        let dev = Pack(devStr);
        while (e.GetNext() case .Ok(let connStr))
        {
            if (connStr.Length != 3) return .Err;
            outConns.Add(Pack(connStr));
        }
        return dev;
    }

    static Dictionary<int32, List<int32>> devices;
    static Dictionary<int32, int64> paths;

    struct Node2 : this(int32 dev, bool dac, bool fft), IHashable
    {
        public int GetHashCode()
        {
            return dev.GetHashCode() ^ dac.GetHashCode() ^ fft.GetHashCode();
        }
    }
    static Dictionary<Node2, int64> paths2;

    static int64 GetPaths(int32 dev)
    {
        if (paths.GetValue(dev) case .Ok(let memo))
            return memo;
        int64 n = 0;
        for (let conn in devices[dev])
            n += GetPaths(conn);
        return paths[dev] = n;
    }

    static int64 GetPaths2(int32 dev, bool dac, bool fft)
    {
        var dac;
        var fft;
        dac ^= dev == Pack("dac");
        fft ^= dev == Pack("fft");
        let node = Node2(dev, dac, fft);
        if (paths2.GetValue(node) case .Ok(let memo))
            return memo;
        int64 n = 0;
        for (let conn in devices[dev])
        {
            n += GetPaths2(conn, dac, fft);
        }
        return paths2[node] = n;
    }

    static void Main(String[] args)
    {
        devices = scope Dictionary<int32, List<int32>>();
        for (let line in Console.In.Lines)
        {
            let conns = scope:: List<int32>();
            let dev = ParseDevice(line, conns);
            devices.Add(dev, conns);
        }

        paths = scope Dictionary<int32, int64>();
        paths[Pack("out")] = 1;
        Console.WriteLine(GetPaths(Pack("you")));

        paths2 = scope Dictionary<Node2, int64>();
        paths2[.(Pack("out"), false, false)] = 1;
        paths2[.(Pack("out"), false, true)] = 0;
        paths2[.(Pack("out"), true, false)] = 0;
        paths2[.(Pack("out"), true, true)] = 0;
        Console.WriteLine(GetPaths2(Pack("svr"), true, true));
    }
}
