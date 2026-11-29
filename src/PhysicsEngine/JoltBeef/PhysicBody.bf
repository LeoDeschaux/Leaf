using Jolt;
using System;
using System.Collections;
using RaylibBeef;
using static Jolt.Jolt;

namespace Leaf;

class PhysicBody
{
	public int ID;

	public Vector3 Position;
	public Vector3 Velocity;
	public JPH_Quat Rotation;
	public Object UserData;
	public bool IsCharacterProxy;

	protected PhysicEngine3D engine;
}

class CharacterProxyPhysic : PhysicBody
{
	public CharacterPhysic Character;

	public this(PhysicEngine3D e)
	{
		engine = e;
		IsCharacterProxy = true;
	}
}

class CapsulePhysic : PhysicBody
{
	public float HalfHeight;
	public float Radius;

	public this(PhysicEngine3D e)
	{
		engine = e;
	}
}

class CharacterPhysic
{
	public JPH_CharacterVirtual* Virtual;
	public int ID;
	public JPH_BodyID InnerBodyID;
	public CharacterProxyPhysic Proxy;

	public Vector3 Position;
	public Vector3 Velocity;
	public JPH_Quat Rotation;

	Object userData;

	public Object UserData
	{
		get => userData;
		set
		{
			userData = value;

			if(Proxy != null)
				Proxy.UserData = value;
		}
	}

	public float Height;
	public float Radius;
	public bool IsGrounded;
	public JPH_ObjectLayer Layer;

	protected PhysicEngine3D engine;

	public this(PhysicEngine3D e)
	{
		engine = e;
	}

	public void SyncProxy()
	{
		if(Proxy == null)
			return;

		Proxy.Position = Position;
		Proxy.Rotation = Rotation;
		Proxy.Velocity = Velocity;
		Proxy.UserData = userData;
	}
}

class SpherePhysic : PhysicBody
{
	public float Radius;

	public this(PhysicEngine3D e)
	{
		engine = e;
	}

	public ~this()
	{
	}
}

class BoxPhysic : PhysicBody
{
    public Vector3 HalfExtents;

    public this(PhysicEngine3D e)
    {
        engine = e;
    }

	public ~this()
	{
	}
}

class ShapePhysic : PhysicBody
{
	public this(PhysicEngine3D e)
	{
		engine = e;
	}
}