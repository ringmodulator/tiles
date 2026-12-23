s.options.numInputBusChannels = 0; // For use with problematic i/o sample rate mispatches
s.boot;

(
SynthDef(
	\voice,
	{
		| out = 0, freq1 = 109, freq2 = 111, ffreq1 = 218, ffreq2 = 222, res = 1.2, mul = 0.5, pan = 0, atk = 20, sus = 600, rel = 20 |
		var osc, env, filter, freq, ffreq, noise, sig, seconds;
		seconds = atk + sus + rel;
		env = Env.new(levels: [0, 1, 1, 0], times: [atk, sus, rel], curve: \sine);
		freq = XLine.kr(freq1, freq2, seconds);
		ffreq = XLine.kr(ffreq1, ffreq2, seconds);
		osc = LFPar.ar(freq: freq); // experiment with other oscillators
		noise = BrownNoise.ar(mul / 4);
		filter = MoogVCF.ar(in: osc, fco: ffreq, res: res); // Changed from MoogLadder to this one
		sig = Pan2.ar(filter, pan);
		Out.ar(out, sig * mul * env.kr(doneAction: 2));
	}
).add;
)

(
// Function to make and play copies of score at scaled durations
~makeRoutine = { | divisor = 1, vol = 0.0 |
	Routine(
		{
			// var root = 61.73, // Low B
			// var root = 65.41, // Low C
			// var root = 73.42, // Low D
			var root = 82, // Low E
			// var root = 98, // G
			// var root = 110, // A
			minorSecond = root * (15/14),
			majorSecond = root * (8/7),
			septimalMinorThird = root * (7/6),
			minorThird = root * (6/5),
			majorThird = root * (5/4),
			perfectFourth = root * (4/3),
			augmentedFourth = root * (7/5),
			diminishedFifth = root * (10/7),
			perfectFifth = root * (3/2),
			minorSixth = root * (8/5),
			majorSixth = root * (5/3),
			minorSeventh = root * (7/4),
			majorSeventh = root * (15/8),
			atk = 60 / divisor,
			rel = 60 / divisor,
			sus = 240 / divisor,
			mul = vol.dbamp,
			baseScore,
			score;

			/* Score elements:
			scheduled time, attack, sustain, release, osc freq, osc detune, filter freq, filter detune, resonance, pan, mul
			*/

			baseScore = [
				[0, atk, sus, rel, root, 1.0, (perfectFifth * 2), 2.0, 0.5, 1.0.rand2, (mul * 0.5)],
				[0, atk, sus, rel, (root * 2), 1.0, (perfectFifth * 4), 2.0, 0.5, 1.0.rand2, mul],
				[300, atk, sus, rel, majorSeventh, 1.0, (majorSeventh * 2), 2.0, 0.8, 1.0.rand2, mul],
				[600, atk, sus, rel, (minorThird * 2), 1.0, (minorThird * 4), 2.0, 1.2, 1.0.rand2, (mul * 0.6)],
				[900, atk, sus, rel, (perfectFifth * 2), 1.0, (perfectFifth * 4), 2.0, 1.2, 1.0.rand2, (mul * 0.6)],
				[1200, atk, sus, rel, (root * 2), 1.0, (root * 4), 2.0, 0.5, 1.0.rand2, (mul*0.5)],
				[1200, atk, sus, rel, root, 1.0, (root * 2), 2.0, 0.5, 1.0.rand2, mul],
			];

			// Scheduling code below fixed by GitHub Copilot. Work to understand what it's doing better. More importantly, I'm not sure it's even doing the right thing. Looking at the node treww, sometimes there are 4 voices instead of 5 for periods of time.
			score = [];
			divisor.do { |rep|
				var offset = rep * ( // calculate time offset for each repeat
					(baseScore.last[0] / divisor) // scheduled time
					+ atk // attack time
					+ sus // sustain time
					+ rel // release time
				);

				// Add offset to scheduled times for each iteration
				score = score ++ baseScore.collect { |item| // returns list with each item modified by function
					var note = item.copy; // why .copy?
					note[0] = (note[0] / divisor) + offset;
					note
				};
			};

			// Play score
			score.do {
				|item, i|
				var time = item[0],
				atk = item[1],
				sus = item[2],
				rel = item[3],
				freq = item[4],
				freq1 = freq + item[5].rand2,
				freq2 = freq + item[5].rand2,
				ffreq = item[6],
				ffreq1 = ffreq + item[7].rand2,
				ffreq2 = ffreq + item[7].rand2,
				res = item[8],
				pan = item [9],
				mul = item[10];

				SystemClock.sched (time, {
					Synth( \voice, [
						\out, 0,
						\atk, atk,
						\sus, sus,
						\rel, rel,
						\freq1, freq1,
						\freq2, freq2,
						\ffreq1, ffreq1,
						\ffreq2, ffreq2,
						\res, res,
						\pan, pan,
						\mul, mul
					]
					)
				})
			};
		}
	)
};
)

// Parameters: divisor (sets duration and number of repeats), vol (sets relative volume in dB)
(
a = ~makeRoutine.(1, -6.0);
a.play;

b = ~makeRoutine.(2, -9.0);
b.play;

c = ~makeRoutine.(3, -12.0);
c.play;

d = ~makeRoutine.(5, -15.0);
d.play;
)

