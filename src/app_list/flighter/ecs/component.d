module app_list.flighter.ecs.component;

import dulse_core.math;

struct TransformComponent
{
	Vec3 pos = Vec3(0f, 0f, 0f);
	Quaternion!float rotate = Quaternion!float(Vec3(0f,0f,1f));
	Vec3 scale = Vec3(1f, 1f, 1f);

	Matrix!(4, 4, float) model_matrix(float scale = 1.0f)
	{
		return matrix_scaling!true(this.scale * scale)
			* rotate.to_matrix.resize!(4, 4)
			* matrix_translate(pos);
	}
}

struct VelocityComponent
{
	Vec3 linear = Vec3(0f, 0f, 0f);
	Vec3 angular = Vec3(0f, 0f, 0f);
}

struct ViewComponent
{
	Vec3 vec_view = Vec3(-3f, 0f, 0f);
	Vec3 vec_target = Vec3(0f, 0f, 0f);
	Vec3 vec_bias = Vec3(0f, 1f, 0f);
}
