// npp-exxos: "Update Notepad++" in the ? menu.
// What it does: reads version.txt in the downloads branch of our GitHub repo, compares it with this build and, if there is a
//   newer one, offers to fetch its installer with the web browser. It never downloads or runs a program by itself.
// Triggered by: IDM_UPDATE_NPP (NppCommands.cpp). The answer comes back as NPPM_INTERNAL_EXXOSUPDATE (NppBigSwitch.cpp).
// Reads: https://raw.githubusercontent.com/exxosuk/npp-exxos/downloads/version.txt, one line such as 8.9.9.1-2. Writes: nothing.
// Depends on: exxos/package.sh making version.txt and the installer's name, and both being copied to the downloads branch.
#pragma once
#include <windows.h>
#include <winhttp.h>
#include <shellapi.h>

#include <array>
#include <atomic>
#include <memory>
#include <string>
#include <thread>

#include "ExxosVersion.h"
#include "resource.h"

#ifndef WINHTTP_FLAG_SECURE_PROTOCOL_TLS1_2
#define WINHTTP_FLAG_SECURE_PROTOCOL_TLS1_2 0x00000800
#endif

namespace exxosUpdate
{
	using Version = std::array<int, 5>; // four numbers of Notepad++, then our build

	inline constexpr wchar_t title[] = L"npp-exxos update";
	inline std::atomic<bool> isChecking{ false };

	// "8.9.9.1-2" or "8.9.9-1". Anything else is refused, as the numbers end up in the download link.
	inline bool parse(const std::wstring& s, Version& v)
	{
		v = {};
		size_t i = 0;
		int part = 0;
		bool isBuild = false;
		for (;;)
		{
			int n = 0;
			const size_t start = i;
			while (i < s.size() && s[i] >= L'0' && s[i] <= L'9' && i - start < 6)
				n = n * 10 + (s[i++] - L'0');
			if (i == start)
				return false;
			v[isBuild ? 4 : part] = n;
			if (isBuild)
				return i == s.size() || s[i] == L'\r' || s[i] == L'\n';
			if (i == s.size())
				return false;
			if (s[i] == L'-')
				isBuild = true;
			else if (s[i] != L'.' || ++part > 3)
				return false;
			++i;
		}
	}

	inline std::wstring productText(const std::wstring& s) { return s.substr(0, s.find(L'-')); }

	inline std::wstring ownText() { return std::wstring(VERSION_PRODUCT_VALUE) + L"-" + NPP_EXXOS_BUILD; }

	inline std::wstring readable(const std::wstring& s)
	{
		return productText(s) + L" build " + s.substr(s.find(L'-') + 1);
	}

	// Empty when it could not be read
	inline std::wstring fetch()
	{
		std::wstring text;
		HINTERNET session = ::WinHttpOpen(L"npp-exxos", WINHTTP_ACCESS_TYPE_DEFAULT_PROXY, WINHTTP_NO_PROXY_NAME, WINHTTP_NO_PROXY_BYPASS, 0);
		if (!session)
			return text;
		::WinHttpSetTimeouts(session, 10000, 10000, 10000, 10000);
		DWORD tls = WINHTTP_FLAG_SECURE_PROTOCOL_TLS1_2; // Windows 7 leaves this off by default, and GitHub takes nothing older
		::WinHttpSetOption(session, WINHTTP_OPTION_SECURE_PROTOCOLS, &tls, sizeof(tls));

		HINTERNET connection = ::WinHttpConnect(session, L"raw.githubusercontent.com", INTERNET_DEFAULT_HTTPS_PORT, 0);
		HINTERNET request = connection ? ::WinHttpOpenRequest(connection, L"GET", L"/exxosuk/npp-exxos/downloads/version.txt", nullptr,
			WINHTTP_NO_REFERER, WINHTTP_DEFAULT_ACCEPT_TYPES, WINHTTP_FLAG_SECURE | WINHTTP_FLAG_REFRESH) : nullptr;
		if (request && ::WinHttpSendRequest(request, WINHTTP_NO_ADDITIONAL_HEADERS, 0, WINHTTP_NO_REQUEST_DATA, 0, 0, 0)
			&& ::WinHttpReceiveResponse(request, nullptr))
		{
			DWORD status = 0;
			DWORD size = sizeof(status);
			::WinHttpQueryHeaders(request, WINHTTP_QUERY_STATUS_CODE | WINHTTP_QUERY_FLAG_NUMBER, WINHTTP_HEADER_NAME_BY_INDEX, &status, &size, WINHTTP_NO_HEADER_INDEX);
			char buffer[64]{};
			DWORD got = 0;
			if (status == 200)
			{
				while (text.size() < 64 && ::WinHttpReadData(request, buffer, sizeof(buffer), &got) && got > 0)
					text.append(buffer, buffer + got);
			}
		}
		if (request)
			::WinHttpCloseHandle(request);
		if (connection)
			::WinHttpCloseHandle(connection);
		::WinHttpCloseHandle(session);

		text.erase(text.find_last_not_of(L"\r\n \t") + 1);
		return text;
	}

	// The answer can take a while on a bad connection, so it is fetched in the background
	inline void check(HWND hwnd)
	{
		if (isChecking.exchange(true))
			return;
		std::thread([hwnd]()
		{
			auto text = std::make_unique<std::wstring>(fetch());
			if (::PostMessage(hwnd, NPPM_INTERNAL_EXXOSUPDATE, 0, reinterpret_cast<LPARAM>(text.get())))
				text.release(); // now belongs to answer()
			else
				isChecking = false;
		}).detach();
	}

	inline void answer(HWND hwnd, LPARAM lParam)
	{
		const std::unique_ptr<std::wstring> latest(reinterpret_cast<std::wstring*>(lParam));
		const std::wstring own = ownText();
		Version theirs{};
		Version ours{};
		if (!latest || !parse(*latest, theirs) || !parse(own, ours))
		{
			if (::MessageBox(hwnd, L"Could not check for a new version.\n\nOpen the downloads page in your web browser instead?", title, MB_YESNO | MB_ICONEXCLAMATION) == IDYES)
				::ShellExecute(hwnd, L"open", L"https://github.com/exxosuk/npp-exxos/tree/downloads", nullptr, nullptr, SW_SHOWNORMAL);
		}
		else if (theirs > ours)
		{
			const std::wstring msg = L"There is a new version: " + readable(*latest) + L"\nYou have: " + readable(own)
				+ L"\n\nDownload the installer with your web browser? Close Notepad++ before you run it. Your settings and open tabs are kept.";
			if (::MessageBox(hwnd, msg.c_str(), title, MB_YESNO | MB_ICONINFORMATION) == IDYES)
			{
				const std::wstring url = L"https://github.com/exxosuk/npp-exxos/raw/downloads/npp-exxos-" + *latest + L"-setup-x64.exe";
				::ShellExecute(hwnd, L"open", url.c_str(), nullptr, nullptr, SW_SHOWNORMAL);
			}
		}
		else
		{
			::MessageBox(hwnd, (L"You have the latest version: " + readable(own)).c_str(), title, MB_OK | MB_ICONINFORMATION);
		}
		isChecking = false;
	}
}
