// Copyright (c) Microsoft Corporation
// The Microsoft Corporation licenses this file to you under the MIT license.
// See the LICENSE file in the project root for more information.

using System;
using System.IO;

namespace ManagedCommon;

// Shared as source so standalone tools can locate the profile without loading WinRT.
// Keep in sync with CommonSharedConstants::APPDATA_PATH.
internal static class PowerToysDataPath
{
#if DEBUG
    internal const string Relative = @"Microsoft\PowerToys.Debug";
#else
    internal const string Relative = @"Microsoft\PowerToys";
#endif

    internal static string Root => Path.Combine(Environment.GetFolderPath(Environment.SpecialFolder.LocalApplicationData), Relative);
}
