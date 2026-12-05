using System;
using Leaf;
using RaylibBeef;
using ImGui;
using System.Net;
using System.Collections;
using static System.Net.Socket;
using static RaylibBeef.Raylib;
using static RaylibBeef.Raymath;

namespace Leaf.Scenes;

[Reflect(.Methods), AlwaysInclude(IncludeAllMethods=true)]
class SceneNetworking : Leaf.BaseScene
{
	enum NetMode
	{
		NONE,
		SERVER,
		CLIENT
	}

	const int32 cDefaultPort = 9096;

	NetMode mMode = .NONE;

	String mHost = new String("127.0.0.1") ~ delete _;
	int32 mPort = cDefaultPort;
	String mMessage = new String("Hello from Leaf") ~ delete _;

	NetServer mServer;
	NetClient mClient;

	public override void DrawScreenSpace()
	{
		ImGui.SetNextWindowSize(.(460, 600), .FirstUseEver);
		if (ImGui.Begin("UDP Networking Demo"))
		{
			switch (mMode)
			{
			case .NONE:
				DrawLobby();
			case .SERVER:
				DrawServerPanel();
			case .CLIENT:
				DrawClientPanel();
			}
		}
		ImGui.End();
	}

	void DrawLobby()
	{
		ImGui.TextWrapped("Run two copies of the game. Host in one, Join in the other. Both talk over UDP.");
		ImGui.Separator();

		ImGui.InputText("Host", mHost);
		ImGui.InputInt("Port", &mPort);

		bool portValid = mPort >= 1 && mPort <= 65535;
		if (!portValid)
			ImGui.Text("Port must be between 1 and 65535");

		if (ImGui.Button("Host (server)") && portValid)
		{
			mServer = new NetServer(mPort);
			mMode = .SERVER;
		}

		ImGui.SameLine();

		if (ImGui.Button("Join (client)") && portValid)
		{
			mClient = new NetClient(mHost, mPort);
			mMode = .CLIENT;
		}

		ImGui.Separator();
		DrawLog(null);
	}

	void DrawServerPanel()
	{
		ImGui.Text(scope $"Server - UDP port {mPort}");
		if (mServer == null || !mServer.Ready)
			ImGui.Text("Not listening (see log)");
		else
			ImGui.Text(scope $"Clients: {mServer.ClientCount}");

		DrawChat(mServer);
	}

	void DrawClientPanel()
	{
		ImGui.Text(scope $"Client - server {mHost}:{mPort}");
		if (mClient == null || !mClient.Ready)
			ImGui.Text("Not connected (see log)");

		DrawChat(mClient);
	}

	void DrawChat(UdpPeer peer)
	{
		ImGui.Separator();

		String messageLabel = scope String("Message");
		bool submit = ImGui.InputText(label: messageLabel, outStrs: mMessage, maxBufferSize: 255, flags: .EnterReturnsTrue);
		if (ImGui.Button("Send") || submit)
		{
			if (peer != null && peer.Ready)
			{
				if (mMode == .SERVER)
					mServer.Send(mMessage);
				else
					mClient.Send(mMessage);
			}
		}

		ImGui.SameLine();

		if (ImGui.Button("Restart scene"))
			Restart();

		ImGui.Separator();
		DrawLog(peer);
	}

	void DrawLog(UdpPeer peer)
	{
		ImGui.BeginChild("##log", .(0, 340));

		bool atBottom = ImGui.GetScrollY() >= ImGui.GetScrollMaxY() - 1.0f;

		if (peer == null)
		{
			ImGui.TextUnformatted("Log appears here once you host or join.");
		}
		else
		{
			for (let entry in peer.Log)
				ImGui.TextUnformatted(entry);
		}

		if (atBottom)
			ImGui.SetScrollHereY(1.0f);

		ImGui.EndChild();
	}
}

class UdpPeer : Leaf.Entity
{
	const int32 cMaxLogEntries = 200;

	protected Socket mSocket;
	protected bool mReady;

	public List<String> Log = new .();

	public bool Ready => mReady;

	public ~this()
	{
		for (let entry in Log)
			delete entry;
		delete Log;
		delete mSocket;
	}

	public override void Update()
	{
		if (!mReady)
			return;

		ReceiveAll();
	}

	protected Result<void, Socket.SocketError> Open(int32 port)
	{
		Socket.Init();

		mSocket = new Socket();
		var res = mSocket.OpenUDP(port);
		if (res case .Err(let err))
		{
			AppendLog(scope $"Cannot bind UDP port {port}: {err}");
			return .Err(err);
		}

		mReady = true;
		return .Ok;
	}

	void ReceiveAll()
	{
		char8* buffer = scope char8[4096]*;

		while (true)
		{
			SockAddr_in from = default;
			var res = mSocket.RecvFrom(buffer, 4096, out from);

			if (res case .Err(let err))
			{
				if (err != .WouldBlock && err != .ConnectionClosed)
					AppendLog(scope $"Receive error: {err}");
				break;
			}

			let readSize = res.Get();
			if (readSize <= 0)
				break;

			HandleDatagram(StringView((char8*)buffer, readSize), from);
		}
	}

	protected virtual void HandleDatagram(StringView message, SockAddr_in from)
	{
	}

	protected void AppendLog(StringView text)
	{
		Log.Add(new String(text));

		while (Log.Count > cMaxLogEntries)
		{
			delete Log[0];
			Log.RemoveAt(0);
		}
	}

	protected static bool SameEndpoint(SockAddr_in a, SockAddr_in b)
	{
		return a.sin_port == b.sin_port
			&& a.sin_addr.b1 == b.sin_addr.b1
			&& a.sin_addr.b2 == b.sin_addr.b2
			&& a.sin_addr.b3 == b.sin_addr.b3
			&& a.sin_addr.b4 == b.sin_addr.b4;
	}

	protected static void AppendEndpointText(SockAddr_in addr, String output)
	{
		uint16 port = (uint16)Socket.htons((int16)addr.sin_port);
		output.AppendF("{}.{}.{}.{}:{}", addr.sin_addr.b1, addr.sin_addr.b2, addr.sin_addr.b3, addr.sin_addr.b4, port);
	}

	protected static Result<SockAddr_in, Socket.SocketError> ResolveIPv4(StringView host, int32 port)
	{
		String hostCopy = scope String(host);
		hostCopy.EnsureNullTerminator();
		var lookup = Socket.GetAddrInfo(StringView(hostCopy.Ptr, hostCopy.Length), (uint16)port);
		if (lookup case .Err(let err))
			return .Err(err);

		var info = lookup.Get();
		defer info.Dispose();

		AddrInfo* current = info.addrInfo;
		while (current != null)
		{
			if (current.ai_family == Socket.AF_INET)
			{
				SockAddr_in endpoint = default;
				endpoint.sin_family = (int16)Socket.AF_INET;
				endpoint.sin_port = (.)Socket.htons((int16)port);
				endpoint.sin_addr = ((SockAddr_in*)current.ai_addr).sin_addr;
				return .Ok(endpoint);
			}

			current = (AddrInfo*)current.ai_next;
		}

		return .Err(.AddressFamilyUnsupported);
	}
}

class NetServer : UdpPeer
{
	List<SockAddr_in> mClients = new .();

	public int ClientCount => mClients.Count;

	public this(int32 port)
	{
		if (Open(port) case .Ok)
			AppendLog(scope $"Listening for UDP datagrams on port {port}");
	}

	public ~this()
	{
		delete mClients;
	}

	public void Send(StringView message)
	{
		if (!mReady)
			return;

		for (let client in mClients)
			mSocket.SendTo(message.Ptr, message.Length, client);

		AppendLog(scope $"> {message}");
	}

	protected override void HandleDatagram(StringView message, SockAddr_in from)
	{
		var endpointText = scope String();
		AppendEndpointText(from, endpointText);

		bool known = false;
		for (let client in mClients)
		{
			if (SameEndpoint(client, from))
			{
				known = true;
				break;
			}
		}

		if (!known)
		{
			mClients.Add(from);
			AppendLog(scope $"{endpointText} joined");
		}

		AppendLog(scope $"{endpointText} > {message}");

		for (let client in mClients)
			mSocket.SendTo(message.Ptr, message.Length, client);
	}
}

class NetClient : UdpPeer
{
	SockAddr_in mServerEndpoint;
	String mTarget = new String() ~ delete _;

	public this(StringView host, int32 port)
	{
		if (Open(0) case .Err)
			return;

		var resolved = ResolveIPv4(host, port);
		if (resolved case .Err(let err))
		{
			AppendLog(scope $"Cannot resolve {host}:{port} - {err}");
			mReady = false;
			return;
		}

		mServerEndpoint = resolved.Get();
		mTarget.AppendF("{}:{}", host, port);
		AppendLog(scope $"Sending to {mTarget}");
	}

	public void Send(StringView message)
	{
		if (!mReady)
			return;

		var res = mSocket.SendTo(message.Ptr, message.Length, mServerEndpoint);
		if (res case .Err(let err))
			AppendLog(scope $"Send failed: {err}");
		else
			AppendLog(scope $"> {message}");
	}

	protected override void HandleDatagram(StringView message, SockAddr_in from)
	{
		AppendLog(scope $"< {message}");
	}
}
