module year2025.day10;

import core.time;
import std.stdio;
import std.stdint;
import std.string;
import std.regex;
import std.exception;
import std.conv;
import std.algorithm;
import std.array;
import std.container;
import std.format;
import std.typecons;
import std.numeric;

import input;
import dict;

// Note on input representation for Part 1:
// Since there's only two possible states for each light (on or off), and each number a button affects
// is just an index to one of those lights, we can turn them into bitfields to vectorize the operations.
// Each array in the input appears to have a maximum length of 10 lights.
// There's definitely not any that get even close to 32 lights, which is what this supports,
// and it would be a trivial find/replace int->int64_t to make this code support up to 64 lights.
struct Machine
{
public:
    this(string _target_state, string _buttons, string _target_joltage)
    {
        _parse_target_state(_target_state);
        // initializing joltage first makes it easier to check the input for validity.
        // We don't want overflows potentially happening (remember, automated bounds checks are controlled by compiler switch)
        // if the joltage array is undersized relative to the buttons.
        _parse_target_joltage(_target_joltage);
        _parse_buttons(_buttons);
    }
    int target_state;
    int[] target_joltage;
    int[] buttons;
private:
    void _parse_target_state(string str)
    {
        int bit;
        // we reverse the string since parsing it right-to-left rather than left-to-right will result
        // in a button wiring index of 0 corresponding to the least significant bit (LSB), while if we parsed
        // left-to-right, then index 0 would correspond to a bit somewhere in the middle, depending on the
        // number of lights, and it would be much more annoying to know which index corresponds to which bit.
        // It's so much cleaner if we just reorder the lights to make 0 the resulting int's LSB.
        foreach_reverse(c; str)
        {
            switch (c)
            {
            case '#':
                bit = 1;
                break;
            case '.':
                bit = 0;
                break;
            default:
                enforce(0, format!("Unexpected character %s appeared in input!")(c));
            }
            target_state = (target_state << 1) | bit;
        }
    }

    void _parse_buttons(string str)
    {
        foreach(i, button_list; str.split(' '))
        {
            auto button_list2 = button_list[1..$-1].split(',').map!(a => a.to!int);
            int button;
            foreach(n; button_list2)
            {
                enforce(n < target_joltage.length.to!int, "Invalid input: button connection exceeds bounds!");
                button |= (1 << n);
            }
            buttons ~= button;
        }
    }

    void _parse_target_joltage(string str)
    {
        target_joltage = str.split(",").map!(a => a.to!int).array;
    }
}

Machine[] parse_input()
{
    return get_input(2025, 10, 2)
        .matchAll(regex(`\[(.+)] (\(.+\)) \{(.+)\}`))
        .map!(a => Machine(a[1], a[2], a[3]))
        .array;
}

// So, uh, apparently we were supposed to see some insights regarding things like parity, which some sources claim is a useful
// insight for Part 2.
// However, this BFS solver is already pretty fast, so we never really had to worry about those.
int solve_machine(const ref Machine machine)
{
    bool[int] visited;
    struct _QueueEntry
    {
        int state;
        int pushes;
    }
    _QueueEntry[] store = [_QueueEntry(0, 0)];
    auto queue = store.heapify!((a, b) => a.pushes > b.pushes);  // need to use > for front to be the smallest value.
    while (!queue.empty)
    {
        auto current = queue.front;
        queue.popFront();
        // Because we can only insert larger elements (because they're sorted based on the pushes parameter, and we always insert current + 1),
        // whenever we encounter a state for the first time, we've gotten there in the fewest possible number of presses. So if we see it again
        // later, we know we're not on the optimal path and can discard it.
        // We don't HAVE to do this on valid inputs, but it's a significant (~15-30x or so) boost to performance.
        // On bad inputs, it should prevent getting stuck in an infinite loop, as *eventually* all reachable states will be visited, thus
        // exhausting the queue.
        bool* ptr = current.state in visited;
        if (ptr is null) visited[current.state] = true;
        else continue;
        foreach(button; machine.buttons)
        {
            int new_state = current.state ^ button;  // bitwise xor takes care of the toggling behavior.
            int new_pushes = current.pushes + 1;
            if (new_state == machine.target_state) 
            {
                return new_pushes;
            }
            queue.insert(_QueueEntry(new_state, new_pushes));
        }
    }
    // Should never trigger on valid inputs, but the code is technically not unreachable
    // in the event that someone passes a bad input.
    enforce(0, "This input appears to have no solution for part 1.");
    assert(0);  // above statement is guaranteed to throw, so this is unreachable.
}

int part_1(Machine[] input)
{
    return input.map!(a => solve_machine(a)).sum;
}

// Well, here's a weird performance case: whether this implementation is faster is dependent on
// whether or not we are in debug mode! This one's faster in debug, but not in release!
// This one (should) be able to churn through combos faster, but maybe the other one skips way more
// of them.
// I think to improve this further we'd need a better ordering so we could early out, but this is not
// a low-hanging fruit optimzation since D's standard library doesn't seem to offer combinations, only permutations,
// and since it's not a compile-time known length, making a good implementation is going to be way more trouble than
// it's worth given the BFS version's performance. There's just not that much time left to shave off.
int solve_machine_v2(const ref Machine machine)
{
	int max = 0;
	for (int i = 0; i < machine.buttons.length; ++i)
	{
		max = (max << 1) | 1;
	}
	int best = int.max;
	for (int i = 0; i <= max; ++i)
	{
		int state = 0;
		int pushed = 0;
		for (int button = 0; button < machine.buttons.length; ++button)
		{
			if (i & (1 << button)) 
			{
				state ^= machine.buttons[button];
				pushed += 1;
			}
		}
		if ((state == machine.target_state) && (pushed < best)) best = pushed;
	}
	enforce(best < int.max, "This input appears to have no solution for part 1.");
	return best;
}

int part_1_v2(Machine[] input)
{
	return input.map!(a => solve_machine_v2(a)).sum;
}

////////////
// PART 2 //
////////////

// has some similarities to Grid2D, of course, but I don't want to be bound by its implementation here just in case
// even though I expect it to mostly just be extra functionality. Can change it later if we want.
struct Matrix
{
	this(int sx, int sy)
	{
		size_x = sx;
		size_y = sy;
		limit_offset = sx * sy;
		var_offset = sx * (sy + 1);
		data.length = sx * (sy + 2);
		data[] = 0;
		for (size_t i = limit_offset; i < data.length; ++i) {
			data[i] = int.max;
		}
	}
	this(const ref Matrix other)
	{
		size_x = other.size_x;
		size_y = other.size_y;
		limit_offset = other.limit_offset;
		var_offset = other.var_offset;
		data = other.data.dup;
	}
	ref int opIndex(int x, int y)
	{
		assert(x < size_x && y < size_y, format!("Not in bounds: %s,%s (size=%sx%s)")(x, y, size_x, size_y));
		return data[y * size_x + x];
	}
	int opIndex(int x, int y) const
	{
		assert(x < size_x && y < size_y);
		return data[y * size_x + x];
	}
	void opIndexAssign(int val, int x, int y)
	{
		assert(x < size_x && y < size_y);
		data[y * size_x + x] = val;
	}
	void swap_x(int x1, int x2)
	{
		assert(x1 < size_x && x2 < size_x);
		for (int y = 0; y < size_y; ++y) {
			int temp = this[x1, y];
			this[x1, y] = this[x2, y];
			this[x2, y] = temp;
		}
		int temp = data[limit_offset + x1];
		data[limit_offset + x1] = data[limit_offset + x2];
		data[limit_offset + x2] = temp;
		temp = data[var_offset + x1];
		data[var_offset + x1] = data[var_offset + x2];
		data[var_offset + x2] = temp;
	}
	void swap_y(int y1, int y2)
	{
		assert(y1 < size_y && y2 < size_y);
		for (int x = 0; x < size_x; ++x) {
			int temp = this[x, y1];
			this[x, y1] = this[x, y2];
			this[x, y2] = temp;
		}
	}
	void scale_row(int y, int n)
	{
		assert(y < size_y);
		for (int x = 0; x < size_x; ++x) {
			this[x, y] *= n;
		}
	}
	void subtract_row(int src, int dest, int src_mag, int dest_mag)
	{
		assert(src < size_y && dest < size_y);
		if (src_mag == 1) {
			for (int x = 0; x < size_x; ++x) {
				this[x, dest] -= dest_mag * this[x, src];
			}
		}
		else {
			int target_mag = lcm(src_mag, dest_mag);
			scale_row(dest, target_mag / dest_mag);
			for (int x = 0; x < size_x; ++x) {
				this[x, dest] -= (target_mag / src_mag) * this[x, src];
			}
		}
	}
	string toString() const
	{
		string output;
		foreach(y; 0..size_y) {
			foreach(x; 0..size_x) {
				output ~= format!("%6d")(this[x, y]);
			}
			output ~= '\n';
		}
		return output;
	}
	void reduce()
	{
		int px = 0;
		int py = 0;
		while (px < size_x && py < size_y) {
			int x = px;
			int y = py;
			while (this[x, y] == 0) {				
				y += 1;
				if (y >= size_y) {
					x += 1;
					if (x >= size_x - 1) {
						// We didn't get to the bottom of the matrix, likely this system is underspecified
						// and we're going to have to make guesses.
						// writefln("Can't go any further! No pivot.\n%s", this);
						// Tidy up and clear out the zero rows while we're at it.
						tidy: for (y = size_y - 1; y >= 0; --y) {
							for (x = 0; x < size_x; ++x) {
								if (this[x, y] != 0) break tidy;
							}
							size_y -= 1;
						}
						return;
					}
					y = py;
				}
			}
			// We should now have detected where the pivot is, but it may require relocation.
			if (y != py) {
				swap_y(y, py);
			}
			if (x != px) {
				swap_x(x, px);
			}
			if (this[px, py] < 0) {
				scale_row(py, -1);
			}
			for (y = py + 1; y < size_y; ++y) {
				if (this[px, y] < 0) {
					scale_row(y, -1);
				}
				else if (this[px, y] == 0) continue;
				subtract_row(py, y, this[px, py], this[px, y]);
			}
			px += 1;
			py += 1;
		}
	}
	// terrible name.
	// Return value of false indicates that there is no solution, which will happen if we had to guess earlier, and the guess is bad.
	bool maybe_solve()
	{
		for (int y = size_y - 1; y >= 0; --y) {
			int encountered = 0;
			int var_x;  // only relevant when encountered == 1
			for (int x = 0; x < size_x - 1; ++x) {
				if (this[x, y] != 0) {
					encountered += 1;
					var_x = x;
				}
			}
			if (encountered == 1) {
				// indicates a potential solution would be non-integer, so it doesn't work
				int value = this[size_x - 1, y] / this[var_x, y];
				if (this[size_x - 1, y] % this[var_x, y] != 0) return false;
				if (value < 0) return false;  // we also don't want negative numbers
				fill_value(var_x, value);
				// Earlier versions of this went back to the beginning of the function here, in case anything had been filled in,
				// but the need to do this appears to have been eliminated -- if we've got an edge case that leaves a few ones
				// behind it'll probably just go to guessing, which seems okay -- at least, it's slightly faster on average than
				// double checking if a previously not-enough-info row now has enough info!
			}
			// If a row of zero coefficients has a nonzero result, there's no solution.
			else if (encountered == 0 && this[size_x - 1, y] != 0) {
				return false;
			}
			// I experimented with returning here if the first row we encounter has more than one non-zero value, since we probably will
			// end up needing to guess in that situation, but it didn't appear to help performance so I did not leave it in.
		}
		// That's as far as we can get for now.
		return true;
	}
	void fill_value(int x, int value)
	{
		data[var_offset + x] = value;
		for (int y = 0; y < size_y; ++y) {
			this[size_x - 1, y] -= value * this[x, y];
			this[x, y] = 0;
		}
	}
	string vars_to_str()
	{
		string output;
		for (int x = 0; x < size_x - 1; ++x) {
			output ~= format("%6s", data[var_offset + x] == int.max ? "?" : data[var_offset + x].to!string);
		}
		return output;
	}
	int solve(int depth = 0)
	{
		reduce();
		int best = int.max;
		int sum = 0;
		if (!maybe_solve()) return best;
		// check if we have a full solution
		for (int x = size_x - 2; x >= 0; --x) {
			if (data[var_offset + x] == int.max) {
				// a guess needs to happen
				for (int g = data[limit_offset + x]; g >= 0; --g) {
					Matrix guess = Matrix(this);
					guess.fill_value(x, g);
					best = min(best, guess.solve(depth + 1));
				}
				// I THINK this will be enough to make sure we do all the possibilities...
				return best;
			}
			else sum += data[var_offset + x];
		}
		// ...and that we should only reach this point if no guesses were required.
		// We do, however, need to make sure that everything cancelled properly.
		foreach (y; 0..size_y) {
			if (this[size_x - 1, y] != 0) return int.max;
		}
		return sum;
	}
	int size_x;
	int size_y;
	int limit_offset;
	int var_offset;
	int[] data;
}

Matrix create_matrix_from_machine(const ref Machine machine)
{
	int size_x = machine.buttons.length.to!int + 1;
	int size_y = machine.target_joltage.length.to!int;

	Matrix mat = Matrix(size_x, size_y);
	// okay so maybe now we're being stubborn about size_t vs. int but certain bounds checks on unsigned size_t are annoying
	// and the runtime will become excessive LONG before we ever fill an int.
	for (int x; x < machine.buttons.length.to!int; ++x) 
	{
		foreach(y; 0..mat.size_y)
		{
			if ((machine.buttons[x] >> y) & 1) {
				mat[x, y] = 1;
				mat.data[mat.limit_offset + x] = min(mat.data[mat.limit_offset + x], machine.target_joltage[y]);
			}
		}
	}
	foreach(y; 0..mat.size_y)
	{
		mat[size_x - 1, y] = machine.target_joltage[y];
	}
	return mat;
}

// For later improvements: The correct answer for our input is 19763
int part_2(Machine[] input)
{
	int sum = 0;
	foreach(i, machine; input)
	{
		Matrix mat = create_matrix_from_machine(machine);
		int result = mat.solve();
		assert(result != int.max, "Didn't find a solution for one of the machines!");
		sum += result;
	}
	return sum;
}

bool run_2025_day10()
{
    auto start_time = MonoTime.currTime;
    auto input = parse_input;
    auto pt1_start = MonoTime.currTime;
    auto pt1_solution = part_1(input);
    auto pt2_start = MonoTime.currTime;
    auto pt2_solution = part_2(input); // part_2(input);
    auto end_time = MonoTime.currTime;
    writefln("Required presses (part 1): %s", pt1_solution);
    writefln("Required presses (part 2): %s", pt2_solution);
    writeln("Elapsed Time:");
    writefln("    Parsing: %s ms", float((pt1_start - start_time).total!"usecs") / 1000);
    writefln("    Part 1: %s ms", float((pt2_start - pt1_start).total!"usecs") / 1000);
    writefln("    Part 2: %s ms", float((end_time - pt2_start).total!"usecs") / 1000);
    writefln("    Total: %s ms", float((end_time - start_time).total!"usecs") / 1000);
    return true;
}
