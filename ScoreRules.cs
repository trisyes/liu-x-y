namespace ScoreJudge;

public static class ScoreRules
{
    public const double PassLine = 60;

    /// <summary>60 分及以上算及格，低于 60 不及格。</summary>
    public static bool IsPass(double score) => score >= PassLine;
}
