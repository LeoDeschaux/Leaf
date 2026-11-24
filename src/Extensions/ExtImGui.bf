using System.Collections;
using System;

using ImGui;
using rlCImGuiBeef;
using static ImGui.ImGui;
using static rlCImGuiBeef.rlCImGuiBeef;

namespace ImGui;

extension ImGui
{
	public static void SetupImGuiPaperAndInkStyle()
	{
		Style* style = ImGui.GetStyle();
		Vec4* colors = &style.Colors;

		style.WindowPadding = Vec2(12.0f, 12.0f);
		style.FramePadding = Vec2(6.0f, 4.0f);
		style.CellPadding = Vec2(6.0f, 4.0f);
		style.ItemSpacing = Vec2(8.0f, 6.0f);
		style.ItemInnerSpacing = Vec2(6.0f, 4.0f);
		style.IndentSpacing = 20.0f;
		style.ScrollbarSize = 14.0f;
		style.GrabMinSize = 12.0f;

		style.WindowRounding = 2.0f;
		style.ChildRounding = 2.0f;
		style.FrameRounding = 2.0f;
		style.PopupRounding = 2.0f;
		style.ScrollbarRounding = 12.0f;
		style.GrabRounding = 2.0f;
		style.TabRounding = 2.0f;

		style.WindowBorderSize = 1.0f;
		style.ChildBorderSize = 1.0f;
		style.PopupBorderSize = 1.0f;
		style.FrameBorderSize = 1.0f;
		style.TabBorderSize = 1.0f;

		Vec4 ink = .(0.12f, 0.12f, 0.12f, 1.00f);
		Vec4 paper = .(0.96f, 0.96f, 0.94f, 1.00f);
		Vec4 paperDark = .(0.92f, 0.92f, 0.90f, 1.00f);
		Vec4 paperDarker = .(0.88f, 0.88f, 0.86f, 1.00f);
		Vec4 rule = .(0.75f, 0.75f, 0.72f, 1.00f);
		Vec4 blueprint = .(0.17f, 0.34f, 0.59f, 1.00f);
		Vec4 blueprintDeep = .(0.12f, 0.25f, 0.45f, 1.00f);

		colors[(int32)Col.Text] = ink;
		colors[(int32)Col.TextDisabled] = .(0.55f, 0.55f, 0.55f, 1.00f);
		colors[(int32)Col.WindowBg] = paper;
		colors[(int32)Col.ChildBg] = .(0.00f, 0.00f, 0.00f, 0.03f);
		colors[(int32)Col.PopupBg] = .(1.00f, 1.00f, 1.00f, 1.00f);

		colors[(int32)Col.Border] = rule;
		colors[(int32)Col.BorderShadow] = .(0.00f, 0.00f, 0.00f, 0.00f);
		colors[(int32)Col.Separator] = .(0.80f, 0.80f, 0.78f, 1.00f);
		colors[(int32)Col.SeparatorHovered] = .(0.17f, 0.34f, 0.59f, 0.78f);
		colors[(int32)Col.SeparatorActive] = blueprint;

		colors[(int32)Col.FrameBg] = .(1.00f, 1.00f, 1.00f, 1.00f);
		colors[(int32)Col.FrameBgHovered] = .(0.90f, 0.92f, 0.95f, 1.00f);
		colors[(int32)Col.FrameBgActive] = .(0.85f, 0.88f, 0.92f, 1.00f);

		colors[(int32)Col.TitleBg] = paperDark;
		colors[(int32)Col.TitleBgActive] = paperDarker;
		colors[(int32)Col.TitleBgCollapsed] = .(0.92f, 0.92f, 0.90f, 0.75f);
		colors[(int32)Col.MenuBarBg] = paperDark;

		colors[(int32)Col.ScrollbarBg] = paper;
		colors[(int32)Col.ScrollbarGrab] = .(0.80f, 0.80f, 0.78f, 1.00f);
		colors[(int32)Col.ScrollbarGrabHovered] = .(0.70f, 0.70f, 0.68f, 1.00f);
		colors[(int32)Col.ScrollbarGrabActive] = .(0.60f, 0.60f, 0.58f, 1.00f);

		colors[(int32)Col.CheckMark] = blueprint;
		colors[(int32)Col.SliderGrab] = .(0.17f, 0.34f, 0.59f, 0.70f);
		colors[(int32)Col.SliderGrabActive] = blueprint;
		colors[(int32)Col.Button] = .(0.17f, 0.34f, 0.59f, 0.08f);
		colors[(int32)Col.ButtonHovered] = .(0.17f, 0.34f, 0.59f, 0.20f);
		colors[(int32)Col.ButtonActive] = .(0.17f, 0.34f, 0.59f, 0.35f);

		colors[(int32)Col.ResizeGrip] = .(0.17f, 0.34f, 0.59f, 0.20f);
		colors[(int32)Col.ResizeGripHovered] = .(0.17f, 0.34f, 0.59f, 0.50f);
		colors[(int32)Col.ResizeGripActive] = .(0.17f, 0.34f, 0.59f, 0.80f);

		colors[(int32)Col.Header] = .(0.17f, 0.34f, 0.59f, 0.12f);
		colors[(int32)Col.HeaderHovered] = .(0.17f, 0.34f, 0.59f, 0.25f);
		colors[(int32)Col.HeaderActive] = .(0.17f, 0.34f, 0.59f, 0.40f);

		colors[(int32)Col.TableHeaderBg] = .(0.90f, 0.90f, 0.88f, 1.00f);
		colors[(int32)Col.TableBorderStrong] = rule;
		colors[(int32)Col.TableBorderLight] = .(0.85f, 0.85f, 0.82f, 1.00f);
		colors[(int32)Col.TableRowBg] = .(0.00f, 0.00f, 0.00f, 0.00f);
		colors[(int32)Col.TableRowBgAlt] = .(0.00f, 0.00f, 0.00f, 0.03f);

		colors[(int32)Col.TabHovered] = .(1.00f, 1.00f, 1.00f, 1.00f);
		colors[(int32)Col.Tab] = paperDark;
		colors[(int32)Col.TabSelected] = .(1.00f, 1.00f, 1.00f, 1.00f);
		colors[(int32)Col.TabSelectedOverline] = blueprint;
		colors[(int32)Col.TabDimmed] = paperDark;
		colors[(int32)Col.TabDimmedSelected] = .(0.96f, 0.96f, 0.94f, 1.00f);
		colors[(int32)Col.TabDimmedSelectedOverline] = .(0.17f, 0.34f, 0.59f, 0.50f);

		colors[(int32)Col.PlotLines] = blueprint;
		colors[(int32)Col.PlotLinesHovered] = blueprintDeep;
		colors[(int32)Col.PlotHistogram] = blueprint;
		colors[(int32)Col.PlotHistogramHovered] = blueprintDeep;

		colors[(int32)Col.TextLink] = blueprint;
		colors[(int32)Col.TextSelectedBg] = .(0.17f, 0.34f, 0.59f, 0.25f);
		colors[(int32)Col.InputTextCursor] = ink;
		colors[(int32)Col.TreeLines] = rule;

		colors[(int32)Col.DragDropTarget] = .(0.17f, 0.34f, 0.59f, 0.90f);
		colors[(int32)Col.NavCursor] = blueprint;
		colors[(int32)Col.NavWindowingHighlight] = .(1.00f, 1.00f, 1.00f, 0.70f);
		colors[(int32)Col.NavWindowingDimBg] = .(0.80f, 0.80f, 0.80f, 0.20f);
		colors[(int32)Col.ModalWindowDimBg] = .(0.10f, 0.10f, 0.10f, 0.35f);

		colors[(int32)Col.DockingPreview] = .(0.17f, 0.34f, 0.59f, 0.40f);
		colors[(int32)Col.DockingEmptyBg] = paper;
	}
}