module year2026.day01;

import core.time;
import std.stdio;
import std.regex;
import std.exception;
import std.conv;
import std.stdint;
import std.algorithm;
import std.string;
import std.exception;

import input;
import year2023.day10;

int[] parse_input()
{
	auto contents = get_input(2026, 1).strip.split(regex("\r?\n"));
	int[] numbers;
	foreach (line; contents)
	{
		numbers ~= line.to!int;
	}
	enforce(numbers.length >= 3, "Input requires at least 3 numbers.");
	return numbers;
}

struct Result
{
	int64_t pt1;
	int64_t pt2;
}

Result solve(int[] input)
{
	// pre-emptive int64_t just in case; it happens a lot when AoC asks to multiply stuff together.
	int[int64_t] counts;
	foreach (num; input)
	{
		int* ptr = num in counts;
		if (ptr) *ptr += 1;
		else counts[num] = 1;
	}
	Result result;
	int64_t[] sorted;
	foreach(key; counts.keys.sort!((a, b) => counts[a] > counts[b])())
	{
		sorted ~= key;
	}
	result.pt1 = sorted[0] * sorted[1] * sorted[2];
	result.pt2 = sorted[$ - 1] * sorted[$ - 2] * sorted[$ - 3];
	return result;
}

bool run_2026_day01()
{
	auto start_time = MonoTime.currTime;
	auto input = parse_input;
	auto pt1_start = MonoTime.currTime;
	auto result = solve(input);
	auto end_time = MonoTime.currTime;
	writefln("??? (part 1): %s", result.pt1);
	writefln("??? (part 2): %s", result.pt2);
	writeln("Elapsed time:");
	writefln("    Parsing: %s ms", float((pt1_start - start_time).total!"usecs") / 1000);
	writefln("    Part 1 + Part 2 (combined solve): %s ms", float((end_time - pt1_start).total!"usecs") / 1000);
	writefln("    Total: %s ms", float((end_time - start_time).total!"usecs") / 1000);

	return true;
}
