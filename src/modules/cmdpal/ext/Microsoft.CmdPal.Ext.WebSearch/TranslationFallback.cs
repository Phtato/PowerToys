// Copyright (c) Microsoft Corporation
// The Microsoft Corporation licenses this file to you under the MIT license.
// See the LICENSE file in the project root for more information.

using System;
using System.IO;
using System.Threading;
using System.Threading.Tasks;
using Microsoft.CmdPal.Common;
using Microsoft.CommandPalette.Extensions;
using Microsoft.CommandPalette.Extensions.Toolkit;

namespace Microsoft.CmdPal.Ext.WebSearch;

internal sealed partial class TranslationFallback : FallbackResultsItem
{
    private readonly string _directory;

    internal TranslationFallback(string directory, string name, IconInfo icon)
        : base(name, BuiltInCommandIds.TranslationFallback)
    {
        _directory = directory;
        Title = name;
        Icon = icon;
    }

    protected override Task<IFallbackCommandResult> QueryAsync(
        FallbackQueryArgs args,
        CancellationToken cancellationToken,
        IProgress<IFallbackCommandResult> progress)
    {
        return Task.Run<IFallbackCommandResult>(
            () =>
            {
                var item = args.RequestedItemCount > 0 ? Lookup(args.Query, cancellationToken) : null;
                return new FallbackQueryResult(args.Query, args.QueryId, item is null ? [] : [item]);
            },
            cancellationToken);
    }

    internal ListItem? Lookup(string query, CancellationToken cancellationToken)
    {
        var word = query.Trim().Replace('’', '\'');
        if (word.Length is 0 or > 96 || !char.IsAsciiLetter(word[0]))
        {
            return null;
        }

        foreach (var ch in word)
        {
            if (!char.IsAsciiLetterOrDigit(ch) && ch is not (' ' or '-' or '\''))
            {
                return null;
            }
        }

        // Each UTF-8 file is sorted by lower-case headword, then contains the
        // pronunciation and definition in two more tab-separated columns.
        word = word.ToLowerInvariant();
        var prefix = word.Length > 1 && char.IsAsciiLetter(word[1]) ? word[..2] : word[..1];
        var path = Path.Combine(_directory, prefix + ".tsv");
        if (!File.Exists(path))
        {
            return null;
        }

        foreach (var line in File.ReadLines(path))
        {
            cancellationToken.ThrowIfCancellationRequested();
            var tab = line.IndexOf('\t');
            if (tab < 0)
            {
                continue;
            }

            var comparison = line.AsSpan(0, tab).SequenceCompareTo(word.AsSpan());
            if (comparison > 0)
            {
                break;
            }

            if (comparison == 0)
            {
                var columns = line.Split('\t', 3);
                if (columns.Length != 3 || string.IsNullOrWhiteSpace(columns[2]))
                {
                    return null;
                }

                var pronunciation = columns[1].Length == 0 ? string.Empty : $"  /{columns[1]}/";
                return new ListItem(new CopyTextCommand(columns[2]))
                {
                    Title = columns[2],
                    Subtitle = $"{Title} · {word}{pronunciation}",
                    Icon = Icon,
                };
            }
        }

        return null;
    }
}
