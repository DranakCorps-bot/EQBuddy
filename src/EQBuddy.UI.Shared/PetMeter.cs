using EQBuddy.Core;

namespace EQBuddy.UI.Shared;

public sealed record PetMeterRow(string Name, string Rate, long Total, int Hits);

/// <summary>Parallel to the ability breakdown. A log name is the finest identity
/// we have, even if two pets answer to it. Old snapshots can lack kind tags.</summary>
public sealed record PetMeter(string Heading, string AbilityHeading, IReadOnlyList<PetMeterRow> Rows)
{
    public static PetMeter? Build(StatsSnapshot snapshot, bool fight, double seconds, long total)
    {
        var pets = PetDamage.Contributors(snapshot, fight);
        if (pets.Count == 0 || pets.Sum(p => p.Total) != total) return null;
        return new("By pet · same names combined", "Abilities · all pets",
            pets.OrderByDescending(p => p.Total).ThenBy(p => p.Name, StringComparer.OrdinalIgnoreCase)
                .Select(p => new PetMeterRow(DisplayName(p.Name),
                    $"{p.Total / Math.Max(1, seconds):0.#} dps", p.Total, p.Hits)).ToList());
    }

    private static string DisplayName(string source) => source switch
    {
        "Pet" => "Unattributed",
        _ when source.StartsWith("Pet (", StringComparison.Ordinal) && source.EndsWith(')') => source[5..^1],
        _ => source, // Keep the provisional "Pet?" marker.
    };

    public static string Signature(PetMeter? meter) => meter is null ? "" :
        string.Join("|", meter.Rows.Select(r => $"{r.Name}:{r.Total}:{r.Hits}:{r.Rate}"));

    // Both phone scopes share a tab label. Don't put today's pet over somebody
    // else's earlier damage, even when only a single claim is still active.
    public static string TitleName(StatsSnapshot s) =>
        s.PetName.Length > 0 && !s.DamageBySource.Any(p => p.Kind == OutputKind.Pet &&
            !string.Equals(p.Name, $"Pet ({s.PetName})", StringComparison.OrdinalIgnoreCase))
            ? s.PetName : "";

    public static string PhoneTitle(StatsSnapshot s) =>
        TitleName(s) is { Length: > 0 } name ? $"Pet — {name}" : "Pet";
}
