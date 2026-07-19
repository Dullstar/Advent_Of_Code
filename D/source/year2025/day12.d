module year2025.day12;

import core.time;
import std.stdio;
import std.format;
import std.conv;
import std.string;
import std.exception;
import std.regex;
import std.math;
import std.algorithm;

import input;
import utility;

// So, uh, this one had an interesting little gimmick that was HOPEFULLY intentional and not just correct-by-coincidence:
// In order to save time trying different combinations of packing by trial and error, I used some simple heuristics to find
// cases where we can just lay presents next to each other without packing, as well as identify regions that are simply too
// small to fit the presents even with perfect packing. The test input, however, still requires an attempt to actually pack
// the presents.
// In my input, however, there were no regions that could not be solved using the heuristics.

struct Present
{
	this(string inp)
	{
		int x = 0;
		size_x = -1;
		foreach(char c; inp) {
			switch (c) {
			case '#':
				data ~= 1;
				x += 1;
				area += 1;
				break;
			case '.':
				data ~= 0;
				x += 1;
				break;
			case '\n':
				if (size_x == -1) size_x = x;
				else enforce(size_x == x, format("Input has inconsistent width! %s != %s\n%s", size_x, x, inp));
				size_y += 1;
				x = 0;
				break;
			case '\r':
				break;  // just ignore these if present
			default:
				enforce(false, format("Unexpected character in input: %c", c));
			}
		}
		bounding_area = size_x * size_y;
	}
	int size_x;
	int size_y;
	int[] data;
	int area;
	int bounding_area;
	string toString() const
	{
		string outp = format("Bounding Box: %sx%s = %s; Area: %s\n", size_x, size_y, bounding_area, area);
		int x = 0;
		foreach(n; data) {
			outp ~= (n == 1) ? '#' : ' ';
			x += 1;
			if (x == size_x) { 
				outp ~= '\n';
				x = 0;
			}
		}
		return outp;
	}
}

struct Region
{
	this(int sx, int sy, string presents_str, size_t n_presents)
	{
		size_x = sx;
		size_y = sy;
		area = sx * sy;
		foreach (present_count; presents_str.split(" ")) {
			presents ~= present_count.to!int;
		}
		enforce(presents.length <= n_presents, "Bad input! Not enough types of presents to satisfy input.");
	}
	string toString() const {
		return format("Region %s x %s; Area=%s; Presents: %s", size_x, size_y, area, presents);
	}
	int size_x;
	int size_y;
	int area;
	int[] presents;
}

struct Input
{
	Present[] presents;
	Region[] regions;
	int largest_bounding_area;
	int largest_size_x;
	int largest_size_y;
}

Input parse_input()
{
    auto contents = get_input(2025, 12);
	
    Input input;
	auto present_regex = regex(`\d+:\n(.+?\n)\n`, "s");
    auto region_regex = regex(`(\d+)x(\d+):\s*(.*)`);

	foreach (match; contents.matchAll(present_regex)) {
		input.presents ~= Present(match[1]);
	}
	foreach (match; contents.matchAll(region_regex)) {
		input.regions ~= Region(match[1].to!int, match[2].to!int, match[3], input.presents.length);
	}

	// fill in some extra info too
	input.largest_bounding_area = input.presents.map!(a => a.bounding_area).maxElement;
	input.largest_size_x = input.presents.map!(a => a.size_x).maxElement;
	input.largest_size_y = input.presents.map!(a => a.size_y).maxElement;
    return input;
}

enum Fits
{
	No,
	Maybe,
	Yes
}

Fits simple_cases(Region region, Input input)
{
	// If the presents take up more squares than we have, then they won't fit no matter how we pack them.
	int present_area = 0;
	for (int i = 0; i < region.presents.length; ++i) {
		present_area += region.presents[i] * input.presents[i].area;
	}
	if (present_area > region.area) {
		return Fits.No;
	}

	// If we can consider just the bounding area, and it fits, then we're good!
	int total_presents = region.presents.sum;
	int squares_x = region.size_x / input.largest_size_x;
	int squares_y = region.size_y / input.largest_size_y;
	if (total_presents <= (squares_x * squares_y)) {
		return Fits.Yes;
	}
	return Fits.Maybe;
}

// Potentially useful observations to figure out how to do this without just brute forcing everything mindlessly:
// It appears that the bounding box of the present is always 3x3.
// The least dense present in the input appears to occupy 5 out of 9 squares.
// The most dense presents appear to occupy 7 out of 9 squares.

int part_1(Input input)
{
	int yes_count;
	foreach(i, region; input.regions) {
		Fits test = region.simple_cases(input);
		enforce(test != Fits.Maybe, "This input requires more precise testing.");
		yes_count += (test == Fits.Yes);
	}
	return yes_count;
}

bool run_2025_day12()
{
	enforce(!is_test_input, "This day's test input has more complex cases than the real input; test input rejected.");
    auto start_time = MonoTime.currTime;
    auto input = parse_input;
    auto pt1_start = MonoTime.currTime;
    auto pt1_solution = part_1(input);
    auto end_time = MonoTime.currTime;
    writefln("Solvable regions (part 1): %s", pt1_solution);
    writeln("[final day: no part 2]");
    writeln("Elapsed Time:");
    writefln("    Parsing: %s ms", float((pt1_start - start_time).total!"usecs") / 1000);
    writefln("    Part 1: %s ms", float((end_time - pt1_start).total!"usecs") / 1000);
    writefln("    Total: %s ms", float((end_time - start_time).total!"usecs") / 1000);
    return true;
}

