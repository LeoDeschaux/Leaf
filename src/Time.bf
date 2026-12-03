using RaylibBeef;
using static RaylibBeef.Raylib;

namespace Leaf;

class Time
{
	public static float TimeScale = 1f;

	private static float m_deltaTime;
	private static float m_fixedDeltaTime = -1.0f;

	public static bool IsFixed => m_fixedDeltaTime > 0.0f;
	public static float DeltaTime => m_fixedDeltaTime > 0.0f ? m_fixedDeltaTime : m_deltaTime;

	private static void UpdateDeltaTime()
	{
		m_deltaTime = GetFrameTime() * TimeScale;
	}

	public static void BeginFixed(float deltaTime)
	{
		m_fixedDeltaTime = deltaTime;
	}

	public static void EndFixed()
	{
		m_fixedDeltaTime = -1.0f;
	}

	public static void ClearDeltaTime()
	{
		m_deltaTime = 0f;
	}
}