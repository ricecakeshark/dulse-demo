module app_list.flighter.ecs.system;

import app_list.flighter.ecs;
import dulse_core.entity;

class TransformSystem : IObjectSystem
{
	void initialize(ObjectManager om) @safe
	{
		return;
	}

	void finalize(ObjectManager om) @safe
	{
		return;
	}

	void process(ObjectManager om) @safe
	{
		foreach (e; om.query!(TransformComponent, VelocityComponent))
		{
		}
		return;
	}
}
