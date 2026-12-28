// Copyright (c) Microsoft Corporation
// The Microsoft Corporation licenses this file to you under the MIT license.
// See the LICENSE file in the project root for more information.

using System.Threading;
using System.Threading.Tasks;
using Microsoft.CmdPal.Common;
using Microsoft.CommandPalette.Extensions;

namespace Microsoft.CmdPal.Ext.WindowWalker.Pages;

internal sealed partial class WindowWalkerFallback : FallbackResultsItem
{
    private readonly WindowWalkerListPage _page;

    internal WindowWalkerFallback(WindowWalkerListPage page)
        : base(Resources.windowwalker_name, BuiltInCommandIds.WindowWalkerFallback)
    {
        _page = page;
        Title = Resources.windowwalker_name;
        Icon = Icons.WindowWalkerIcon;
    }

    protected override Task<IFallbackCommandResult> QueryAsync(
        FallbackQueryArgs args,
        CancellationToken cancellationToken,
        IProgress<IFallbackCommandResult> progress)
    {
        var query = args.Query.Trim();
        if (query.Length < 2 || args.RequestedItemCount == 0)
        {
            return Task.FromResult<IFallbackCommandResult>(new FallbackQueryResult(args.Query, args.QueryId, []));
        }

        return Task.Run<IFallbackCommandResult>(
            () =>
            {
                var matches = _page.SearchFromHome(query, cancellationToken);
                return CreateResult(args, matches, args.RequestedItemCount);
            },
            cancellationToken);
    }

    private static FallbackQueryResult CreateResult(FallbackQueryArgs args, IListItem[] matches, uint requested)
    {
        var count = (int)Math.Min(requested, (uint)matches.Length);
        return new FallbackQueryResult(
            args.Query,
            args.QueryId,
            matches[..count],
            count < matches.Length,
            (additional, token, _) =>
            {
                token.ThrowIfCancellationRequested();
                return Task.FromResult<IFallbackCommandResult>(CreateResult(args, matches, (uint)count + additional));
            });
    }
}
