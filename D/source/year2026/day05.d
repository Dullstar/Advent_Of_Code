module year2026.day05;

import core.time;
import std.stdio;
import std.regex;
import std.exception;
import std.conv;
import std.string;
import std.algorithm;

import input;

enum ButtonType
{
	Number,
	Mult,
	Div,
	Replace,
	Oct,
	Bksp
}

struct Button
{
	ButtonType type;
	int a;
	int b;
}

Button string_to_button(string str)
{
	enforce(str.length >= 1, "Invalid input: empty button string.");
	if (str == "oct") return Button(ButtonType.Oct, 0, 0);
	else if (str == "bksp") return Button(ButtonType.Bksp, 0, 0);
	else if (str[0] == '*') return Button(ButtonType.Mult, str[1..$].to!int, 0);
	else if (str[0] == '/') return Button(ButtonType.Div, str[1..$].to!int, 0);
	else
	{
		auto spl_str = str.split("->");
		if (spl_str.length == 1) return Button(ButtonType.Number, str.to!int, 0);
		else if (spl_str.length == 2) return Button(ButtonType.Replace, spl_str[0].to!int, spl_str[1].to!int);
		enforce(0, "Unable to parse button string.");
	}
	assert(0);
}

Button[] parse_input()
{
	auto raw_buttons = get_input(2026, 5).strip.matchAll(regex(`\[(.+?)\]`));
	Button[] buttons;
	foreach (match; raw_buttons)
	{
		buttons ~= string_to_button(match[1]);
	}
	return buttons;
}

string use_button(Button button, string input)
{
	final switch (button.type)
	{
	case ButtonType.Number:
		if (input == "0") return button.a.to!string;
		return input ~ button.a.to!string;
	case ButtonType.Mult:
		return (input.to!int * button.a).to!string;
	case ButtonType.Div:
		return (input.to!int / button.a).to!string;
	case ButtonType.Replace:
		string output;
		foreach (c; input)
		{
			// ASCII char isn't comparable to int without modification
			if ((c ^ 0x30) == button.a) output ~= button.b.to!string;
			else output ~= c;
		}
		return output;
	case ButtonType.Oct:
		return format!("%o")(input.to!int);
	case ButtonType.Bksp:
		if (input.length <= 1) return "0";
		else return input[0..$-1];
	}
}

struct Part1Result
{
	int result;
	bool[int] obtainable;
}

Part1Result part_1(Button[] buttons)
{
	Part1Result result;
	result.obtainable[0] = true;  // always obtainable by pressing no buttons
	enforce(buttons.length >= 3, "Need at least 3 buttons!");
	
	// ONE BUTTON PRESS
	foreach(button; buttons)
	{
		string current = "0";
		auto next = use_button(button, current);
		result.obtainable[next.to!int] = true;
	}

	// TWO BUTTON PRESSES  --  remember, the same button can be pressed multiple times, and order matters!
	foreach(b1; buttons)
	foreach(b2; buttons)
	{
		string current = "0";
		current = use_button(b1, current);
		current = use_button(b2, current);
		result.obtainable[current.to!int] = true;
	}

	// THREE BUTTON PRESSES
	foreach(b1; buttons)
	foreach(b2; buttons)
	foreach(b3; buttons)
	{
		string current = "0";
		current = use_button(b1, current);
		current = use_button(b2, current);
		current = use_button(b3, current);
		result.obtainable[current.to!int] = true;
	}

	foreach(number; result.obtainable.keys)
	{
		result.result += number;
	}
	return result;
}

string use_button2(Button button, string input)
{
	if (button.type == ButtonType.Number && input.length >= 4) return input;
	string output = use_button(button, input);
	if (output.length >= 5) return input;
	return output;
}

int part_2(Button[] buttons, bool[int] obtainable)
{
	int[] new_obtainable = obtainable.keys;

	while (new_obtainable.length > 0)
	{
		int[] new_new_obtainable;
		foreach(current; new_obtainable)
		foreach(button; buttons)
		{
			int next = use_button2(button, current.to!string).to!int;
			bool* ptr = next in obtainable;
			if (!ptr) 
			{
				new_new_obtainable ~= next;
				obtainable[next] = true;
			}
		}
		new_obtainable = new_new_obtainable;
	}
	return obtainable.keys.sum;
}

bool run_2026_day05()
{
	auto start_time = MonoTime.currTime;
	auto input = parse_input;
	auto pt1_start = MonoTime.currTime;
	auto pt1_solution = part_1(input);
	auto pt2_start = MonoTime.currTime;
	auto pt2_solution = part_2(input, pt1_solution.obtainable);
	auto end_time = MonoTime.currTime;
	writefln("Sum of obtainable numbers in three presses (part 1): %s", pt1_solution.result);
	writefln("Sum of all obtainable numbers (part 2): %s", pt2_solution);
	writeln("Elapsed time:");
	writefln("    Parsing: %s ms", float((pt1_start - start_time).total!"usecs") / 1000);
	writefln("    Part 1: %s ms", float((pt2_start - pt1_start).total!"usecs") / 1000);
	writefln("    Part 2: %s ms", float((end_time - pt2_start).total!"usecs") / 1000);
	writefln("    Total: %s ms", float((end_time - start_time).total!"usecs") / 1000);

	return true;
}
