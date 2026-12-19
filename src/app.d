module myapp;

import app_list;
import dulse_core;
import dulse_sdl;
import dulse_runtime;

import std.conv : text;
import std.stdio;
import core.memory : GC;

void main()
{
	Core core;
	GraphicsSubsystem graphics;
	TimerSubsystem timer;
	LoggerSubsystem logger;
	InputSubsystem input;
	MixerSubsystem mixer;
	scope AppInterface[] app_list;
	scope LoopedInt!(4) app_index, app_index_next;

	import std.process;
	import std.exception : enforce;

	auto builder = dulse_core.file.file.FileHandler("bin/win-x86_64/shader_build_helper.exe");

	enforce(builder.exist);
	if (builder.exist)
	{
		auto pid = spawnProcess(
			[
			builder.path,
			"--src=shader/src/glsl", "--dest=shader/build/SPIRV",
			"-v=2"
		],
			stdin, stdout, stderr,
		);
		wait(pid);
	}

	core = new Core();
	core.subsystem.append!(GfxSubsystemList)();
	core.initialize();
	core.subsystem.query(timer, graphics, logger, input, mixer);
	graphics.context.initialize(
		1920, 1080, "Dulse-demo with SDL3 GPU_API (Vulkan backend)",
		GpuBackend.vulkan
	);

	Archive music_archive;
	Track bgm_track;
	Audio bgm_1;

	music_archive = new Archive(Path("bgm/resource.zip"));

	mixer.create(bgm_track, bgm_1);
	//bgm_1.load("./bgm/Cat_life.mp3");
	import std.zip;
	bgm_1.load_buffer(
		music_archive.read(Path("Cat_life.mp3"))
		//music_archive.expand(music_archive.directory["Cat_life.mp3"])
	);
	bgm_track.set(bgm_1).set_gain(0.2f).play();

	app_list = [
		cast(AppInterface) new CubeDeferDemo(core),
		new TextApp(core),
		new ParticleDemo(core),
		new ComputeDemo(core),
		//new GuageDemo(core),
	];
	app_list[app_index].initialize();

	while (core.continuable)
	{
		core.process();

		if (input.keyboard.pressed_just(Scancode.escape))
		{
			writeln("pressed ESC");
			core.bus.send(new QuitMessage());
		}

		if (input.keyboard.pressed_just(Scancode.left))
		{
			app_index_next = app_index - 1;
		}

		if (input.keyboard.pressed_just(Scancode.right))
		{
			app_index_next = app_index + 1;
		}

		if (app_index_next != app_index)
		{
			app_list[app_index].finalize();
			timer.sleep(100);
			app_list[app_index_next].initialize();
			app_index = app_index_next;
		}
		app_list[app_index].process();
		app_list[app_index].draw();
	}

	app_list[app_index].finalize();
	graphics.context.finalize();
	core.finalize();
	GC.collect();
	writeln(GC.profileStats);

	return;
}
