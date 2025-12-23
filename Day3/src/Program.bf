using System;
using System.Collections;
using System.Diagnostics;
using System.IO;

namespace AoC2025.Day3;

class Program
{
    static uint8 MaxJoltageWith2(StringView bank)
    {
        uint8 max = 0;
        for (let i in 0 ... (bank.Length - 2))
        {
            for (let j in (i+1) ..< bank.Length)
            {
                let buf = scope String(2);
                buf.Append(bank[i]);
                buf.Append(bank[j]);
                let j = uint8.Parse(buf);
                if (max < j)
                    max = j;
            }
        }
        return max;
    }

    struct Node : this(StringView bank, int n), IHashable
    {
        public int GetHashCode()
        {
            return bank.GetHashCode() * 12 + n;
        }
    }
    static Dictionary<Node, uint64> memo;

    static uint64 MaxJoltageWithN(StringView bank, int n)
    {
        if (memo.GetValue(.(bank, n)) case .Ok(let knownMax))
            return knownMax;
        Debug.Assert(bank.Length >= n);
        Debug.Assert(n > 0);
        if (bank.Length == n)
            return uint64.Parse(bank);
        uint64 max = MaxJoltageWithN(bank[1...], n);
        for (let i in 0 ..< (bank.Length - n))
        {
            let buf = scope String(n);
            bank[i].ToString(buf);
            if (n > 1)
            {
                let sub = MaxJoltageWithN(bank[(i+1)...], n-1);
                sub.ToString(buf);
            }
            let j = uint64.Parse(buf);
            if (max < j)
                max = j;
        }
        memo.Add(.(bank, n), max);
        return max;
    }

    static void Main(String[] args)
    {
        memo = new Dictionary<Node, uint64>();
        let banks = scope List<String>(200);
        for (let line in Console.In.Lines)
            banks.Add(new String(line));

        uint16 total2 = 0;
        for (let bank in banks)
            total2 += MaxJoltageWith2(bank);
        Console.WriteLine(total2);

        uint64 total12 = 0;
        for (let bank in banks)
            total12 += MaxJoltageWithN(bank, 12);
        Console.WriteLine(total12);

        for (let bank in banks)
            delete bank;
        delete memo;
    }
}
