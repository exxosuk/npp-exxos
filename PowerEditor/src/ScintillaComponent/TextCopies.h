// This file is part of npp-exxos, an unofficial fork of Notepad++
// Copyright (C)2026 exxos

// This program is free software: you can redistribute it and/or modify
// it under the terms of the GNU General Public License as published by
// the Free Software Foundation, either version 3 of the License, or
// at your option any later version.
//
// This program is distributed in the hope that it will be useful,
// but WITHOUT ANY WARRANTY; without even the implied warranty of
// MERCHANTABILITY or FITNESS FOR A PARTICULAR PURPOSE.  See the
// GNU General Public License for more details.
//
// You should have received a copy of the GNU General Public License
// along with this program.  If not, see <https://www.gnu.org/licenses/>.

// Keeps a copy of every open file in <user settings>\textcopies, so that a tab can still show its text at the
// next start when the drive is missing (floppy, USB stick, network PC that is switched off).
// A copy is made when a file is opened, reloaded or saved. It is only read when the real file cannot be found.
// Unsaved edits are not handled here: Notepad++'s own periodic backup already does that.

#pragma once

#include <windows.h>
#include <cstdint>
#include <cwctype>
#include <set>
#include <string>
#include <vector>

#include "Common.h"
#include "Parameters.h"

namespace TextCopies
{
	inline constexpr int64_t MAX_FILE_SIZE = 20 * 1024 * 1024; // bigger files are left out

	inline std::wstring folder()
	{
		std::wstring dir = NppParameters::getInstance().getUserPath();
		pathAppend(dir, L"textcopies");
		return dir;
	}

	// One fixed name per full path: hash of the lower-case path, then the file's own name so a person can recognise it
	inline std::wstring nameFor(const std::wstring& fullPath)
	{
		uint64_t hash = 14695981039346656037ULL; // FNV-1a
		for (wchar_t c : fullPath)
		{
			hash ^= static_cast<uint64_t>(std::towlower(c));
			hash *= 1099511628211ULL;
		}

		wchar_t hex[17]{};
		swprintf_s(hex, 17, L"%016llx", static_cast<unsigned long long>(hash));

		const size_t slash = fullPath.find_last_of(L"\\/");
		std::wstring shortName = slash == std::wstring::npos ? fullPath : fullPath.substr(slash + 1);
		if (shortName.length() > 60)
			shortName.resize(60);
		for (wchar_t& c : shortName)
		{
			if (c < 32 || wcschr(L"<>:\"/\\|?*", c))
				c = L'_';
		}
		return std::wstring(hex) + L"_" + shortName + L".copy";
	}

	inline std::wstring pathFor(const std::wstring& fullPath)
	{
		std::wstring path = folder();
		pathAppend(path, nameFor(fullPath));
		return path;
	}

	// Byte for byte. False if either cannot be read, or is over the size limit.
	inline bool isSameContent(const std::wstring& path1, const std::wstring& path2)
	{
		const auto read = [](const std::wstring& path, std::vector<char>& content)
		{
			HANDLE h = ::CreateFileW(path.c_str(), GENERIC_READ, FILE_SHARE_READ | FILE_SHARE_WRITE | FILE_SHARE_DELETE, nullptr, OPEN_EXISTING, FILE_ATTRIBUTE_NORMAL, nullptr);
			if (h == INVALID_HANDLE_VALUE)
				return false;
			LARGE_INTEGER size{};
			DWORD got = 0;
			bool isRead = ::GetFileSizeEx(h, &size) && size.QuadPart <= MAX_FILE_SIZE;
			if (isRead)
			{
				content.resize(static_cast<size_t>(size.QuadPart));
				isRead = content.empty() || (::ReadFile(h, content.data(), static_cast<DWORD>(content.size()), &got, nullptr) && got == content.size());
			}
			::CloseHandle(h);
			return isRead;
		};
		std::vector<char> content1;
		std::vector<char> content2;
		return read(path1, content1) && read(path2, content2) && content1 == content2;
	}

	inline bool isEnabled()
	{
		const NppGUI& nppGui = NppParameters::getInstance().getNppGUI();
		return nppGui._keepTextOfAllTabs && nppGui._rememberLastSession;
	}

	// The copy to use for a missing file, or an empty string when there is none
	inline std::wstring find(const std::wstring& fullPath)
	{
		if (!isEnabled())
			return {};
		std::wstring path = pathFor(fullPath);
		return doesFileExist(path.c_str()) ? path : std::wstring();
	}

	// Call only when the real file has just been read or written
	inline void store(const std::wstring& fullPath)
	{
		if (!isEnabled())
			return;

		WIN32_FILE_ATTRIBUTE_DATA source{};
		if (!getFileAttributesExWithTimeout(fullPath.c_str(), &source) || (source.dwFileAttributes & FILE_ATTRIBUTE_DIRECTORY))
			return;

		LARGE_INTEGER size{};
		size.LowPart = source.nFileSizeLow;
		size.HighPart = source.nFileSizeHigh;
		const std::wstring target = pathFor(fullPath);
		if (size.QuadPart > MAX_FILE_SIZE)
		{
			::DeleteFile(target.c_str()); // the file has grown: an old copy would mislead
			return;
		}

		WIN32_FILE_ATTRIBUTE_DATA existing{};
		if (::GetFileAttributesEx(target.c_str(), GetFileExInfoStandard, &existing)
			&& existing.nFileSizeLow == source.nFileSizeLow && existing.nFileSizeHigh == source.nFileSizeHigh
			&& ::CompareFileTime(&existing.ftLastWriteTime, &source.ftLastWriteTime) == 0)
			return; // already up to date

		::CreateDirectory(folder().c_str(), NULL);

		const std::wstring temp = target + L".tmp";
		if (::CopyFile(fullPath.c_str(), temp.c_str(), FALSE))
		{
			::SetFileAttributes(temp.c_str(), FILE_ATTRIBUTE_NORMAL); // the original may be read-only or hidden
			::SetFileAttributes(target.c_str(), FILE_ATTRIBUTE_NORMAL);
			if (::MoveFileEx(temp.c_str(), target.c_str(), MOVEFILE_REPLACE_EXISTING))
				return;
		}
		::SetFileAttributes(temp.c_str(), FILE_ATTRIBUTE_NORMAL);
		::DeleteFile(temp.c_str());
	}

	// Deletes the copies of files that are no longer open
	inline void prune(const std::vector<std::wstring>& openFiles)
	{
		std::set<std::wstring> wanted;
		if (isEnabled())
		{
			for (const auto& f : openFiles)
				wanted.insert(nameFor(f));
		}

		const std::wstring dir = folder();
		WIN32_FIND_DATA found{};
		HANDLE hFind = ::FindFirstFile((dir + L"\\*.copy*").c_str(), &found);
		if (hFind == INVALID_HANDLE_VALUE)
			return;
		do
		{
			if (!(found.dwFileAttributes & FILE_ATTRIBUTE_DIRECTORY) && !wanted.contains(found.cFileName))
				::DeleteFile((dir + L"\\" + found.cFileName).c_str());
		} while (::FindNextFile(hFind, &found));
		::FindClose(hFind);
	}
}
