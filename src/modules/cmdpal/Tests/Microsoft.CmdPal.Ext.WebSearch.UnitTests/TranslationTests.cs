// Copyright (c) Microsoft Corporation
// The Microsoft Corporation licenses this file to you under the MIT license.
// See the LICENSE file in the project root for more information.

using System.IO;
using System.Threading;
using Microsoft.CmdPal.Ext.UnitTestBase;
using Microsoft.CommandPalette.Extensions.Toolkit;
using Microsoft.VisualStudio.TestTools.UnitTesting;

namespace Microsoft.CmdPal.Ext.WebSearch.UnitTests;

[TestClass]
public class TranslationTests : CommandPaletteUnitTestBase
{
    [TestMethod]
    public void ExactMatchShowsPronunciationAndCopiesDefinition()
    {
        var directory = Directory.CreateTempSubdirectory();
        try
        {
            var path = Path.Combine(directory.FullName, "ed.tsv");
            File.WriteAllText(path, "eddy\t\t漩涡\nedge\tedʒ\t边缘，优势\n");
            using var provider = new TranslationCommandsProvider(directory.FullName);
            var fallback = (TranslationFallback)provider.FallbackCommands()[0];
            var item = fallback.Lookup(" EDGE ", CancellationToken.None);
            Assert.IsNotNull(item);
            Assert.AreEqual("边缘，优势", item.Title);
            StringAssert.Contains(item.Subtitle, "edge");
            StringAssert.Contains(item.Subtitle, "edʒ");
            Assert.AreEqual(item.Title, ((CopyTextCommand)item.Command!).Text);
            Assert.IsNull(fallback.Lookup("edg", CancellationToken.None));
            Assert.IsNull(fallback.Lookup("edge.exe", CancellationToken.None));
            Assert.IsNull(fallback.Lookup("../edge", CancellationToken.None));
            Assert.IsNull(fallback.Lookup("apple", CancellationToken.None));
        }
        finally
        {
            directory.Delete(recursive: true);
        }
    }
}
