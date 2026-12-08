s.options.numInputBusChannels = 0; // For use with problematic i/o sample rate mispatchesx
s.boot;

(
SynthDef(
	\voice,
	{
		| out = 0, freq1 = 109, freq2 = 111, ffreq1 = 218, ffreq2 = 222, res = 1.2, mul = 0.5, pan = 0, atk = 20, sus = 600, rel = 20 |
		var osc, env, filter, freq, ffreq, sig, seconds;
		seconds = atk + sus + rel;
		env = Env.new(levels: [0.0001, 1, 1, 0.0001], times: [atk, sus, rel], curve: \exp);
		freq = XLine.kr(freq1, freq2, seconds);
		ffreq = XLine.kr(ffreq1, ffreq2, seconds);
		osc = LFTri.ar(freq: freq);
		filter = MoogLadder.ar(in: osc, ffreq: ffreq, res: res);
		sig = Pan2.ar(filter, pan);
		Out.ar(out, sig * mul * env.kr(doneAction: 2));
	}
).add;
)

(
// Function to make and play copies of score at scaled durations
~makeRoutine = { | divisor = 1 |
	Routine(
		{
			// var root = 61.73, // Low B
			// var root = 73.42, // Low D
			var root = 98, // G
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
			sus = 600 / divisor,
			baseScore,
			score;

			/* Score elements:
			scheduled time, attack, sustain, release, osc freq, osc detune, filter freq, filter detune, resonance, pan, mul
			*/

			baseScore = [
				[(0 / divisor), atk, sus, rel, perfectFifth, 1.0, (perfectFifth * 2), 2.0, 1.2, 1.0.rand2, 0.5],
				[(0 / divisor), atk, sus, rel, perfectFifth, 1.0, (perfectFifth * 2), 2.0, 1.2, 1.0.rand2, 0.5],
				[(15 / divisor), atk, sus, rel, root, 1.0, (root * 2), 2.0, 1.2, 1.0.rand2, 0.5],
				[(15 / divisor), atk, sus, rel, root, 1.0, (root * 2), 2.0, 1.2, 1.0.rand2, 0.5],
				[(30 / divisor), atk, sus, rel, (perfectFifth * 2), 1.0, (perfectFifth * 4), 2.0, 1.2, 1.0.rand2, 0.5],
				[(30 / divisor), atk, sus, rel, (perfectFifth * 2), 1.0, (perfectFifth * 4), 2.0, 1.2, 1.0.rand2, 0.5],
				[(45 / divisor), atk, sus, rel, (root * 2), 1.0, (root * 4), 2.0, 1.2, 1.0.rand2, 0.5],
				[(45 / divisor), atk, sus, rel, (root * 2), 1.0, (root * 4), 2.0, 1.2, 1.0.rand2, 0.5],
				[(60 / divisor), atk, sus, rel, (root * 2), 1.0, (root * 4), 2.0, 1.2, 1.0.rand2, 0.5],
				[(60 / divisor), atk, sus, rel, (root * 2), 1.0, (root * 4), 2.0, 1.2, 1.0.rand2, 0.5],
				[(90 / divisor), atk, sus, rel, root, 1.0, (root * 2), 2.0, 1.2, 1.0.rand2, 0.5],
				[(90 / divisor), atk, sus, rel, root, 1.0, (root * 2), 2.0, 1.2, 1.0.rand2, 0.5],
				[(105 / divisor), atk, sus, rel, root, 1.0, (root * 2), 2.0, 1.2, 1.0.rand2, 0.5],
				[(105 / divisor), atk, sus, rel, root, 1.0, (root * 2), 2.0, 1.2, 1.0.rand2, 0.5],
				[(120 / divisor), atk, sus, rel, (perfectFifth * 2), 1.0, (perfectFifth * 4), 2.0, 1.2, 1.0.rand2, 0.5],
				[(120 / divisor), atk, sus, rel, (perfectFifth * 2), 1.0, (perfectFifth * 4), 2.0, 1.2, 1.0.rand2, 0.5],
			];

			// The scheduled times in the baseScore need to get updated every time the score gets repeated, or they all get played at once starting at time 0. For the version above, need to add (120/divisor) + atk + sus + rel (720 total) to every iteration.
			score = baseScore;
            if (divisor > 1)
			{
				(divisor - 1).do {
				| i |
				var lastNote = score.last, // Get current last note of score
				delay = lastNote[0] + lastNote[1] + lastNote[2] + lastNote[3]; // Calculate new "zero time" to add to scheduled note times of next repeat
				baseScore.size.do { // iterate through baseScore, adding delay to first element
					| i |
					baseScore[i][0] = baseScore[i][0] + delay;
				};
				score = score ++ baseScore;
			};} {};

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

(
x = ~makeRoutine.(1);
y = ~makeRoutine.(2);
z = ~makeRoutine.(3);
x.play;
y.play;
z.play;
)
