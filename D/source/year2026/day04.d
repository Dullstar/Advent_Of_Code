module year2026.day04;

import core.time;
import std.stdio;
import std.regex;
import std.exception;
import std.conv;
import std.string;

import input;

enum BarcodeColor: ubyte
{
	any = 0,
	r = 1,
	o = 2,
	y = 4,
	g = 8,
	b = 16,
	v = 32
}

static immutable BarcodeColor[] COLORS = [
	BarcodeColor.r, 
	BarcodeColor.o, 
	BarcodeColor.y, 
	BarcodeColor.g, 
	BarcodeColor.b, 
	BarcodeColor.v
];

enum N_COLORS = 6;

struct Input
{
	BarcodeColor[][] pt1;
	BarcodeColor[] pt2;
}

Input parse_input()
{
	Input input;
	auto contents = get_input(2026, 4).strip.split(regex("\r?\n"));
	foreach(str; contents)
	{
		BarcodeColor[] seq;
		seq.length = str.length;
		for (size_t i = 0; i < str.length; ++i)
		{
			if (str[i] == '?') 
			{
				seq[i] = BarcodeColor.any;
				input.pt2 ~= BarcodeColor.any;
			}
			else 
			{
				BarcodeColor c = str[i].to!string.to!BarcodeColor;
				seq[i] = c;
				input.pt2 ~= c;
			}
		}
		input.pt1 ~= seq;
	}
	return input;
}

// Note: not a general purpose function, it's hardcoded to the length we actually have.
int count_bits(ubyte c)
{
	int result = 0;
	for (int i = 0; i < N_COLORS; ++i)
	{
		result += (c & 1);
		c >>= 1;
	}
	return result;
}

bool test_sequence(BarcodeColor[] seq, BarcodeColor color, size_t start, size_t stride)
{
	for (size_t i = start; i < seq.length; i += stride)
	{
		if (seq[i] != BarcodeColor.any && seq[i] != color) 
		{
			return false;
		}
	}
	return true;
}

bool try_solve_sequence(BarcodeColor[] seq, ubyte unique, size_t length)
{
	outer: for (size_t i = 0; i < length; ++i)
	{
		// First, fill what the color should be.
		if (seq[i] == BarcodeColor.any)
		{
			foreach(color; COLORS)
			{
				if (!(color & unique)) continue;
				if (test_sequence(seq, color, i, length)) continue outer;
			}
			return false;
		}
		else
		{
			if (test_sequence(seq, seq[i], i, length)) continue outer;
			return false;
		}
	}
	return true;
}

int solve_sequence(BarcodeColor[] seq)
{
	ubyte unique_field;
	foreach (BarcodeColor c; seq)
	{
		unique_field |= c.to!ubyte;
	}
	int unique = unique_field.count_bits();
	if (unique <= 1) return 1;

	for (size_t i = 2; i < seq.length; ++i)
	{
		if (try_solve_sequence(seq, unique_field, i)) return i.to!int;
	}
	return seq.length.to!int;
}

int part_1(BarcodeColor[][] input)
{
	int result = 0;
	foreach (sequence; input)
	{
		result += solve_sequence(sequence);
	}
	return result;
}

int part_2(BarcodeColor[] input)
{
	return solve_sequence(input);
}

bool run_2026_day04()
{
	auto start_time = MonoTime.currTime;
	auto input = parse_input;
	auto pt1_start = MonoTime.currTime;
	auto pt1_solution = part_1(input.pt1);
	auto pt2_start = MonoTime.currTime;
	auto pt2_solution = part_2(input.pt2);
	auto end_time = MonoTime.currTime;
	writefln("Required instructions (part 1): %s", pt1_solution);
	writefln("Required instructions (part 2): %s", pt2_solution);
	writeln("Elapsed time:");
	writefln("    Parsing: %s ms", float((pt1_start - start_time).total!"usecs") / 1000);
	writefln("    Part 1: %s ms", float((pt2_start - pt1_start).total!"usecs") / 1000);
	writefln("    Part 2: %s ms", float((end_time - pt2_start).total!"usecs") / 1000);
	writefln("    Total: %s ms", float((end_time - start_time).total!"usecs") / 1000);

	return true;
}
