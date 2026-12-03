module year2026.day02;

import core.time;
import std.stdio;
import std.regex;
import std.exception;
import std.conv;
import std.format;
import std.string;

import input;

static immutable ORDER = [0, 5, 4, 3, 2, 1]; // rvbgyo
enum COLOR = "case '%s': input ~= %d; break;";

int[] parse_input()
{
	auto contents = get_input(2026, 2).strip;
	int[] input;
	foreach(char c; contents)
	{
		switch (c)
		{
		mixin(COLOR.format('r', 0));
		mixin(COLOR.format('o', 1));
		mixin(COLOR.format('y', 2));
		mixin(COLOR.format('g', 3));
		mixin(COLOR.format('b', 4));
		mixin(COLOR.format('v', 5));
		default: break;
		}
	}
	return input;
}

int part_1(int[] input)
{
	int dist = 0;
	foreach(waypoint; input)
	{
		int index = dist % 6;
		if (waypoint <= index)
		{
			dist += 6;
		}
		dist += (waypoint - index);
	}
	return dist;
}

int part_2(int[] input)
{
	int[6] counts;
	foreach (waypoint; input)
	{
		counts[waypoint] += 1;
	}
	// Start value of 1 ccounts for starting on red, as the first red will contribute 6 instead of 5.
	// If red is missing, it should cancel out [untested, not relevant in my input or any of the provided test cases]
	int dist = 1;
	int correction = 0;
	int last_nonzero;
	for (int i = 1; i < 6; ++i)
	{
		if (counts[ORDER[i]] != 0) last_nonzero = i;
	}
	for (int i = 0; i < last_nonzero + 1; ++i)
	{
		dist += 6 * (counts[ORDER[i]]) - 1;
	}
	dist -= correction;
	return dist;
}

bool run_2026_day02()
{
	auto start_time = MonoTime.currTime;
	auto input = parse_input;
	auto pt1_start = MonoTime.currTime;
	auto pt1_solution = part_1(input);
	auto pt2_start = MonoTime.currTime;
	auto pt2_solution = part_2(input);
	auto end_time = MonoTime.currTime;
	writefln("Distance traveled (part 1): %s", pt1_solution);
	writefln("Distance traveled (part 2): %s", pt2_solution);
	writeln("Elapsed time:");
	writefln("    Parsing: %s ms", float((pt1_start - start_time).total!"usecs") / 1000);
	writefln("    Part 1: %s ms", float((pt2_start - pt1_start).total!"usecs") / 1000);
	writefln("    Part 2: %s ms", float((end_time - pt2_start).total!"usecs") / 1000);
	writefln("    Total: %s ms", float((end_time - start_time).total!"usecs") / 1000);

	return true;
}
