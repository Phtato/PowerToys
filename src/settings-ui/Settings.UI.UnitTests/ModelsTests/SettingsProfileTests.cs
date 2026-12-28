// Copyright (c) Microsoft Corporation
// The Microsoft Corporation licenses this file to you under the MIT license.
// See the LICENSE file in the project root for more information.

using System;
using System.IO;
using Microsoft.PowerToys.Settings.UI.Library;
using Microsoft.VisualStudio.TestTools.UnitTesting;

namespace Microsoft.PowerToys.Settings.UI.UnitTests.ModelsTests;

[TestClass]
public class SettingsProfileTests
{
    [TestMethod]
    public void GeneralAndModuleSettingsUseTheBuildProfile()
    {
#if DEBUG
        const string profile = "PowerToys.Debug";
#else
        const string profile = "PowerToys";
#endif
        var root = Path.Combine(Environment.GetFolderPath(Environment.SpecialFolder.LocalApplicationData), "Microsoft", profile);
        var paths = new SettingPath();
        Assert.AreEqual(Path.Combine(root, "settings.json"), paths.GetSettingsPath(string.Empty));
        Assert.AreEqual(Path.Combine(root, "FancyZones", "settings.json"), paths.GetSettingsPath("FancyZones"));
        Assert.AreEqual(Path.Combine(root, "Keyboard Manager", "default.json"), paths.GetSettingsPath("Keyboard Manager", "default.json"));
    }
}
