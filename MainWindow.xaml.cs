using System.Windows;
using System.Windows.Input;
using System.Windows.Media;

namespace ScoreJudge;

public partial class MainWindow : Window
{
    private static readonly Brush PassBrush = new SolidColorBrush(Color.FromRgb(0x2F, 0x9E, 0x5B));
    private static readonly Brush FailBrush = new SolidColorBrush(Color.FromRgb(0xD4, 0x3B, 0x3B));

    public MainWindow()
    {
        InitializeComponent();
        Loaded += (_, _) => ScoreInput.Focus();
    }

    private void JudgeButton_Click(object sender, RoutedEventArgs e)
    {
        Judge();
    }

    private void ScoreInput_KeyDown(object sender, KeyEventArgs e)
    {
        if (e.Key == Key.Enter)
        {
            Judge();
        }
    }

    private void Judge()
    {
        string text = ScoreInput.Text.Trim();

        if (!double.TryParse(text, out double score))
        {
            MessageBox.Show(this, "请输入有效的数字分数。", "提示",
                MessageBoxButton.OK, MessageBoxImage.Warning);
            ScoreInput.Focus();
            ScoreInput.SelectAll();
            return;
        }

        bool pass = ScoreRules.IsPass(score);
        string result = pass ? "及格" : "不及格";

        ResultText.Text = "结果：" + result;
        ResultText.Foreground = pass ? PassBrush : FailBrush;

        MessageBox.Show(this, result, "判定结果",
            MessageBoxButton.OK,
            pass ? MessageBoxImage.Information : MessageBoxImage.Warning);
    }
}
