#import "ViewController.h"
#import <UserNotifications/UserNotifications.h>

static NSString * const kGoalKey = @"hydrate_goal";
static NSString * const kTodayKey = @"hydrate_today";
static NSString * const kTodayDateKey = @"hydrate_today_date";
static NSString * const kGlassMlKey = @"hydrate_glass_ml";

@interface ViewController ()
@property (nonatomic, strong) UILabel *titleLabel;
@property (nonatomic, strong) UILabel *subtitleLabel;
@property (nonatomic, strong) UILabel *progressLabel;
@property (nonatomic, strong) UILabel *detailLabel;
@property (nonatomic, strong) UIProgressView *progressView;
@property (nonatomic, strong) UILabel *streakLabel;
@property (nonatomic, strong) UIStepper *goalStepper;
@property (nonatomic, strong) UILabel *goalValueLabel;
@property (nonatomic, strong) UISegmentedControl *glassControl;
@property (nonatomic, assign) NSInteger goal;
@property (nonatomic, assign) NSInteger todayCount;
@property (nonatomic, assign) NSInteger glassMl;
@end

@implementation ViewController

- (void)viewDidLoad {
    [super viewDidLoad];
    self.view.backgroundColor = [UIColor colorWithRed:0.95 green:0.98 blue:1.0 alpha:1.0];
    self.navigationItem.title = @"HydrateMate";
    self.navigationController.navigationBar.prefersLargeTitles = YES;

    [self loadState];
    [self buildUI];
    [self refreshUI];
    [self scheduleReminders];
}

- (void)loadState {
    NSUserDefaults *d = [NSUserDefaults standardUserDefaults];
    NSInteger savedGoal = [d integerForKey:kGoalKey];
    self.goal = savedGoal > 0 ? savedGoal : 8;
    self.glassMl = [d integerForKey:kGlassMlKey] > 0 ? [d integerForKey:kGlassMlKey] : 250;

    NSString *savedDate = [d stringForKey:kTodayDateKey];
    NSString *today = [self todayString];
    if ([savedDate isEqualToString:today]) {
        self.todayCount = [d integerForKey:kTodayKey];
    } else {
        self.todayCount = 0;
        [d setObject:today forKey:kTodayDateKey];
        [d setInteger:0 forKey:kTodayKey];
    }
}

- (void)saveState {
    NSUserDefaults *d = [NSUserDefaults standardUserDefaults];
    [d setInteger:self.goal forKey:kGoalKey];
    [d setInteger:self.todayCount forKey:kTodayKey];
    [d setObject:[self todayString] forKey:kTodayDateKey];
    [d setInteger:self.glassMl forKey:kGlassMlKey];
    [d synchronize];
}

- (NSString *)todayString {
    NSDateFormatter *f = [[NSDateFormatter alloc] init];
    f.dateFormat = @"yyyy-MM-dd";
    return [f stringFromDate:[NSDate date]];
}

- (void)buildUI {
    UIScrollView *scroll = [[UIScrollView alloc] init];
    scroll.translatesAutoresizingMaskIntoConstraints = NO;
    [self.view addSubview:scroll];

    UIView *content = [[UIView alloc] init];
    content.translatesAutoresizingMaskIntoConstraints = NO;
    [scroll addSubview:content];

    [NSLayoutConstraint activateConstraints:@[
        [scroll.topAnchor constraintEqualToAnchor:self.view.safeAreaLayoutGuide.topAnchor],
        [scroll.leadingAnchor constraintEqualToAnchor:self.view.leadingAnchor],
        [scroll.trailingAnchor constraintEqualToAnchor:self.view.trailingAnchor],
        [scroll.bottomAnchor constraintEqualToAnchor:self.view.bottomAnchor],
        [content.topAnchor constraintEqualToAnchor:scroll.topAnchor],
        [content.leadingAnchor constraintEqualToAnchor:scroll.leadingAnchor],
        [content.trailingAnchor constraintEqualToAnchor:scroll.trailingAnchor],
        [content.bottomAnchor constraintEqualToAnchor:scroll.bottomAnchor],
        [content.widthAnchor constraintEqualToAnchor:scroll.widthAnchor]
    ]];

    self.subtitleLabel = [[UILabel alloc] init];
    self.subtitleLabel.text = @"Small sips, steady energy. Track your water through the day.";
    self.subtitleLabel.font = [UIFont systemFontOfSize:14];
    self.subtitleLabel.textColor = [UIColor colorWithWhite:0.35 alpha:1.0];
    self.subtitleLabel.numberOfLines = 0;

    UIView *card = [self cardView];
    self.progressLabel = [[UILabel alloc] init];
    self.progressLabel.font = [UIFont systemFontOfSize:40 weight:UIFontWeightHeavy];
    self.progressLabel.textColor = [UIColor colorWithRed:0.06 green:0.45 blue:0.85 alpha:1.0];

    self.detailLabel = [[UILabel alloc] init];
    self.detailLabel.font = [UIFont systemFontOfSize:15 weight:UIFontWeightMedium];
    self.detailLabel.textColor = [UIColor colorWithWhite:0.25 alpha:1.0];
    self.detailLabel.numberOfLines = 0;

    self.progressView = [[UIProgressView alloc] initWithProgressViewStyle:UIProgressViewStyleDefault];
    self.progressView.progressTintColor = [UIColor colorWithRed:0.06 green:0.45 blue:0.85 alpha:1.0];
    self.progressView.trackTintColor = [UIColor colorWithRed:0.86 green:0.92 blue:0.98 alpha:1.0];
    self.progressView.transform = CGAffineTransformMakeScale(1.0f, 2.0f);

    self.streakLabel = [[UILabel alloc] init];
    self.streakLabel.font = [UIFont systemFontOfSize:13];
    self.streakLabel.textColor = [UIColor colorWithWhite:0.4 alpha:1.0];
    self.streakLabel.numberOfLines = 0;

    UIStackView *cardStack = [[UIStackView alloc] initWithArrangedSubviews:@[self.progressLabel, self.detailLabel, self.progressView, self.streakLabel]];
    cardStack.axis = UILayoutConstraintAxisVertical;
    cardStack.spacing = 10;
    cardStack.translatesAutoresizingMaskIntoConstraints = NO;
    [card addSubview:cardStack];
    [NSLayoutConstraint activateConstraints:@[
        [cardStack.topAnchor constraintEqualToAnchor:card.topAnchor constant:18],
        [cardStack.leadingAnchor constraintEqualToAnchor:card.leadingAnchor constant:16],
        [cardStack.trailingAnchor constraintEqualToAnchor:card.trailingAnchor constant:-16],
        [cardStack.bottomAnchor constraintEqualToAnchor:card.bottomAnchor constant:-18]
    ]];

    UIButton *addBtn = [UIButton buttonWithType:UIButtonTypeSystem];
    [addBtn setTitle:@"＋  Log a glass" forState:UIControlStateNormal];
    addBtn.titleLabel.font = [UIFont systemFontOfSize:18 weight:UIFontWeightBold];
    addBtn.backgroundColor = [UIColor colorWithRed:0.06 green:0.45 blue:0.85 alpha:1.0];
    [addBtn setTitleColor:[UIColor whiteColor] forState:UIControlStateNormal];
    addBtn.layer.cornerRadius = 14;
    addBtn.contentEdgeInsets = UIEdgeInsetsMake(14, 16, 14, 16);
    [addBtn addTarget:self action:@selector(addGlass) forControlEvents:UIControlEventTouchUpInside];

    UIButton *undoBtn = [UIButton buttonWithType:UIButtonTypeSystem];
    [undoBtn setTitle:@"Undo" forState:UIControlStateNormal];
    undoBtn.titleLabel.font = [UIFont systemFontOfSize:16 weight:UIFontWeightSemibold];
    undoBtn.backgroundColor = [UIColor colorWithRed:0.90 green:0.94 blue:0.99 alpha:1.0];
    [undoBtn setTitleColor:[UIColor colorWithRed:0.06 green:0.45 blue:0.85 alpha:1.0] forState:UIControlStateNormal];
    undoBtn.layer.cornerRadius = 14;
    undoBtn.contentEdgeInsets = UIEdgeInsetsMake(14, 16, 14, 16);
    [undoBtn addTarget:self action:@selector(undoGlass) forControlEvents:UIControlEventTouchUpInside];

    UIStackView *btnRow = [[UIStackView alloc] initWithArrangedSubviews:@[addBtn, undoBtn]];
    btnRow.axis = UILayoutConstraintAxisHorizontal;
    btnRow.spacing = 12;
    btnRow.distribution = UIStackViewDistributionFillEqually;

    UIView *settings = [self cardView];
    UILabel *settingsTitle = [[UILabel alloc] init];
    settingsTitle.text = @"Settings";
    settingsTitle.font = [UIFont systemFontOfSize:18 weight:UIFontWeightBold];

    UILabel *goalLabel = [[UILabel alloc] init];
    goalLabel.text = @"Daily goal (glasses)";
    goalLabel.font = [UIFont systemFontOfSize:14];
    goalLabel.textColor = [UIColor colorWithWhite:0.35 alpha:1.0];

    self.goalValueLabel = [[UILabel alloc] init];
    self.goalValueLabel.font = [UIFont systemFontOfSize:18 weight:UIFontWeightBold];
    self.goalValueLabel.textAlignment = NSTextAlignmentRight;

    self.goalStepper = [[UIStepper alloc] init];
    self.goalStepper.minimumValue = 1;
    self.goalStepper.maximumValue = 20;
    self.goalStepper.value = self.goal;
    [self.goalStepper addTarget:self action:@selector(goalChanged:) forControlEvents:UIControlEventValueChanged];

    UIStackView *goalRow = [[UIStackView alloc] initWithArrangedSubviews:@[goalLabel, self.goalValueLabel, self.goalStepper]];
    goalRow.axis = UILayoutConstraintAxisHorizontal;
    goalRow.spacing = 10;
    goalRow.alignment = UIStackViewAlignmentCenter;

    UILabel *glassLabel = [[UILabel alloc] init];
    glassLabel.text = @"Glass size";
    glassLabel.font = [UIFont systemFontOfSize:14];
    glassLabel.textColor = [UIColor colorWithWhite:0.35 alpha:1.0];

    self.glassControl = [[UISegmentedControl alloc] initWithItems:@[@"200 ml", @"250 ml", @"300 ml"]];
    if (self.glassMl == 200) self.glassControl.selectedSegmentIndex = 0;
    else if (self.glassMl == 300) self.glassControl.selectedSegmentIndex = 2;
    else self.glassControl.selectedSegmentIndex = 1;
    [self.glassControl addTarget:self action:@selector(glassChanged:) forControlEvents:UIControlEventValueChanged];

    UIButton *remindBtn = [UIButton buttonWithType:UIButtonTypeSystem];
    [remindBtn setTitle:@"Enable 2-hour reminders (8am–8pm)" forState:UIControlStateNormal];
    remindBtn.titleLabel.font = [UIFont systemFontOfSize:14 weight:UIFontWeightSemibold];
    [remindBtn addTarget:self action:@selector(scheduleReminders) forControlEvents:UIControlEventTouchUpInside];

    UIStackView *settingsStack = [[UIStackView alloc] initWithArrangedSubviews:@[settingsTitle, goalRow, glassLabel, self.glassControl, remindBtn]];
    settingsStack.axis = UILayoutConstraintAxisVertical;
    settingsStack.spacing = 12;
    settingsStack.translatesAutoresizingMaskIntoConstraints = NO;
    [settings addSubview:settingsStack];
    [NSLayoutConstraint activateConstraints:@[
        [settingsStack.topAnchor constraintEqualToAnchor:settings.topAnchor constant:16],
        [settingsStack.leadingAnchor constraintEqualToAnchor:settings.leadingAnchor constant:16],
        [settingsStack.trailingAnchor constraintEqualToAnchor:settings.trailingAnchor constant:-16],
        [settingsStack.bottomAnchor constraintEqualToAnchor:settings.bottomAnchor constant:-16]
    ]];

    UILabel *tip = [[UILabel alloc] init];
    tip.text = @"Tip: keep a bottle nearby. HydrateMate is a habit helper, not medical advice.";
    tip.font = [UIFont systemFontOfSize:12];
    tip.textColor = [UIColor colorWithWhite:0.45 alpha:1.0];
    tip.numberOfLines = 0;
    tip.textAlignment = NSTextAlignmentCenter;

    UIStackView *main = [[UIStackView alloc] initWithArrangedSubviews:@[self.subtitleLabel, card, btnRow, settings, tip]];
    main.axis = UILayoutConstraintAxisVertical;
    main.spacing = 16;
    main.translatesAutoresizingMaskIntoConstraints = NO;
    [content addSubview:main];
    [NSLayoutConstraint activateConstraints:@[
        [main.topAnchor constraintEqualToAnchor:content.topAnchor constant:16],
        [main.leadingAnchor constraintEqualToAnchor:content.leadingAnchor constant:16],
        [main.trailingAnchor constraintEqualToAnchor:content.trailingAnchor constant:-16],
        [main.bottomAnchor constraintEqualToAnchor:content.bottomAnchor constant:-24]
    ]];
}

- (UIView *)cardView {
    UIView *v = [[UIView alloc] init];
    v.backgroundColor = [UIColor whiteColor];
    v.layer.cornerRadius = 18;
    v.layer.shadowColor = [UIColor blackColor].CGColor;
    v.layer.shadowOpacity = 0.06;
    v.layer.shadowRadius = 8;
    v.layer.shadowOffset = CGSizeMake(0, 2);
    return v;
}

- (void)refreshUI {
    self.goalValueLabel.text = [NSString stringWithFormat:@"%ld", (long)self.goal];
    self.progressLabel.text = [NSString stringWithFormat:@"%ld / %ld", (long)self.todayCount, (long)self.goal];
    NSInteger ml = self.todayCount * self.glassMl;
    NSInteger goalMl = self.goal * self.glassMl;
    float pct = self.goal > 0 ? (float)self.todayCount / (float)self.goal : 0;
    if (pct > 1) pct = 1;
    self.progressView.progress = pct;
    self.detailLabel.text = [NSString stringWithFormat:@"%ld ml today • goal %ld ml (%d%%)", (long)ml, (long)goalMl, (int)(pct * 100)];
    if (self.todayCount >= self.goal) {
        self.streakLabel.text = @"Goal reached for today. Nice work.";
    } else {
        NSInteger left = self.goal - self.todayCount;
        self.streakLabel.text = [NSString stringWithFormat:@"%ld glass%@ to go. Next sip counts.", (long)left, left == 1 ? @"" : @"es"];
    }
}

- (void)addGlass {
    self.todayCount += 1;
    [self saveState];
    [self refreshUI];
    UIImpactFeedbackGenerator *h = [[UIImpactFeedbackGenerator alloc] initWithStyle:UIImpactFeedbackStyleLight];
    [h impactOccurred];
}

- (void)undoGlass {
    if (self.todayCount > 0) self.todayCount -= 1;
    [self saveState];
    [self refreshUI];
}

- (void)goalChanged:(UIStepper *)s {
    self.goal = (NSInteger)s.value;
    [self saveState];
    [self refreshUI];
}

- (void)glassChanged:(UISegmentedControl *)c {
    if (c.selectedSegmentIndex == 0) self.glassMl = 200;
    else if (c.selectedSegmentIndex == 2) self.glassMl = 300;
    else self.glassMl = 250;
    [self saveState];
    [self refreshUI];
}

- (void)scheduleReminders {
    UNUserNotificationCenter *center = [UNUserNotificationCenter currentNotificationCenter];
    [center removePendingNotificationRequestsWithIdentifiers:@[@"hydrate.reminder"]];
    [center removeAllPendingNotificationRequests];

    NSArray *hours = @[@8,@10,@12,@14,@16,@18,@20];
    for (NSNumber *h in hours) {
        UNMutableNotificationContent *content = [[UNMutableNotificationContent alloc] init];
        content.title = @"HydrateMate";
        content.body = @"Time for a glass of water. Small sips add up.";
        content.sound = [UNNotificationSound defaultSound];

        NSDateComponents *comp = [[NSDateComponents alloc] init];
        comp.hour = [h integerValue];
        comp.minute = 0;
        UNCalendarNotificationTrigger *trigger = [UNCalendarNotificationTrigger triggerWithDateMatchingComponents:comp repeats:YES];
        NSString *ident = [NSString stringWithFormat:@"hydrate.%@", h];
        UNNotificationRequest *req = [UNNotificationRequest requestWithIdentifier:ident content:content trigger:trigger];
        [center addNotificationRequest:req withCompletionHandler:nil];
    }

    UIAlertController *a = [UIAlertController alertControllerWithTitle:@"Reminders scheduled"
                                                                message:@"HydrateMate will nudge you every 2 hours from 8:00 to 20:00 (if notifications are allowed)."
                                                         preferredStyle:UIAlertControllerStyleAlert];
    [a addAction:[UIAlertAction actionWithTitle:@"OK" style:UIAlertActionStyleDefault handler:nil]];
    [self presentViewController:a animated:YES completion:nil];
}

@end
