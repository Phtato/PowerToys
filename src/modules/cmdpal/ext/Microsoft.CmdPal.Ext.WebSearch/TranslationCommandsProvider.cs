// Copyright (c) Microsoft Corporation
// The Microsoft Corporation licenses this file to you under the MIT license.
// See the LICENSE file in the project root for more information.

using Microsoft.CommandPalette.Extensions;
using Microsoft.CommandPalette.Extensions.Toolkit;

namespace Microsoft.CmdPal.Ext.WebSearch;

public sealed partial class TranslationCommandsProvider : CommandProvider
{
    private readonly TranslationFallback _fallback;

    public TranslationCommandsProvider(string dictionaryDirectory)
    {
        Id = "com.microsoft.cmdpal.translation";
        DisplayName = "英汉翻译";
        Icon = new IconInfo("\uE8F1");
        _fallback = new TranslationFallback(dictionaryDirectory, DisplayName, Icon);
    }

    public override ICommandItem[] TopLevelCommands() => [];

    public override IFallbackCommandItem[] FallbackCommands() => [_fallback];
}
