//
//  EllipsePageControlTests.m
//  EllipsePageControlTests
//

#import <XCTest/XCTest.h>
@import EllipsePageControl;

@interface TestDelegate : NSObject <EllipsePageControlDelegate>
@property (nonatomic) NSInteger lastIndex;
@property (nonatomic) NSInteger callCount;
@end

@implementation TestDelegate
- (instancetype)init {
    if (self = [super init]) {
        _lastIndex = -1;
    }
    return self;
}
- (void)ellipsePageControlClick:(EllipsePageControl *)pageControl index:(NSInteger)clickIndex {
    self.lastIndex = clickIndex;
    self.callCount += 1;
}
@end

@interface EllipsePageControlTests : XCTestCase
@property (nonatomic, strong) EllipsePageControl *control;
@end

@implementation EllipsePageControlTests

- (void)setUp {
    [super setUp];
    self.control = [[EllipsePageControl alloc] initWithFrame:CGRectMake(0, 0, 320, 30)];
    self.control.numberOfPages = 5;
}

- (void)testDefaults {
    EllipsePageControl *c = [[EllipsePageControl alloc] initWithFrame:CGRectMake(0, 0, 100, 20)];
    XCTAssertEqual(c.numberOfPages, 0);
    XCTAssertEqual(c.currentPage, 0);
    XCTAssertTrue(CGSizeEqualToSize(c.otherControlSize, CGSizeMake(6, 6)));
    XCTAssertTrue(CGSizeEqualToSize(c.currentControlSize, CGSizeMake(12, 6)));
    XCTAssertEqual(c.controlSpacing, 8);
    XCTAssertNotNil(c.otherColor);
    XCTAssertNotNil(c.currentColor);
}

- (void)testCreatesOneDotPerPage {
    XCTAssertEqual(self.control.subviews.count, 5u);
    self.control.numberOfPages = 3;
    XCTAssertEqual(self.control.subviews.count, 3u);
    self.control.numberOfPages = 0;
    XCTAssertEqual(self.control.subviews.count, 0u);
}

- (void)testSelectedDotIsWiderThanOthers {
    UIView *selected = [self.control viewWithTag:1000];
    UIView *other = [self.control viewWithTag:1001];
    XCTAssertEqualWithAccuracy(selected.frame.size.width, 12, 0.01);
    XCTAssertEqualWithAccuracy(other.frame.size.width, 6, 0.01);
}

- (void)testCurrentControlWidthUpdatesSelectedDot {
    self.control.currentControlWidth = 30;
    XCTAssertEqualWithAccuracy(self.control.currentControlSize.width, 30, 0.01);
    XCTAssertEqualWithAccuracy(self.control.currentControlSize.height, 6, 0.01);
    UIView *selected = [self.control viewWithTag:1000];
    XCTAssertEqualWithAccuracy(selected.frame.size.width, 30, 0.01);
}

- (void)testDotsAreCentered {
    CGFloat contentWidth = 4 * (6 + 8) + 12;
    UIView *first = [self.control viewWithTag:1000];
    XCTAssertEqualWithAccuracy(first.frame.origin.x, (320 - contentWidth) / 2, 0.01);
}

- (void)testSettingCurrentPageNotifiesDelegate {
    TestDelegate *delegate = [TestDelegate new];
    self.control.delegate = delegate;
    self.control.currentPage = 3;
    XCTAssertEqual(self.control.currentPage, 3);
    XCTAssertEqual(delegate.lastIndex, 3);
    XCTAssertEqual(delegate.callCount, 1);
}

- (void)testOutOfRangeCurrentPageIsIgnored {
    self.control.currentPage = 2;
    self.control.currentPage = 99;
    XCTAssertEqual(self.control.currentPage, 2);
    self.control.currentPage = -1;
    XCTAssertEqual(self.control.currentPage, 2);
}

- (void)testShrinkingPagesClampsCurrentPage {
    self.control.currentPage = 4;
    self.control.numberOfPages = 2;
    XCTAssertEqual(self.control.currentPage, 1);
}

- (void)testNilColorsResetToDefaults {
    self.control.currentColor = [UIColor redColor];
    XCTAssertEqualObjects(self.control.currentColor, [UIColor redColor]);
    self.control.currentColor = nil;
    XCTAssertNotNil(self.control.currentColor);
    XCTAssertNotEqualObjects(self.control.currentColor, [UIColor redColor]);
}

- (void)testAccessibilityValueDescribesPosition {
    self.control.currentPage = 1;
    XCTAssertEqualObjects(self.control.accessibilityValue, @"Page 2 of 5");
    XCTAssertTrue(self.control.isAccessibilityElement);
    [self.control accessibilityIncrement];
    XCTAssertEqual(self.control.currentPage, 2);
    [self.control accessibilityDecrement];
    XCTAssertEqual(self.control.currentPage, 1);
}

- (void)testCreatedFromCoder {
    // Controls loaded from a storyboard/xib go through initWithCoder: and must still get their defaults.
    NSData *data = [NSKeyedArchiver archivedDataWithRootObject:self.control requiringSecureCoding:NO error:nil];
    XCTAssertNotNil(data);
    NSKeyedUnarchiver *unarchiver = [[NSKeyedUnarchiver alloc] initForReadingFromData:data error:nil];
    unarchiver.requiresSecureCoding = NO;
    EllipsePageControl *decoded = [unarchiver decodeObjectForKey:NSKeyedArchiveRootObjectKey];
    XCTAssertNotNil(decoded);
    XCTAssertTrue(CGSizeEqualToSize(decoded.currentControlSize, CGSizeMake(12, 6)));
    XCTAssertEqual(decoded.controlSpacing, 8);
}

- (void)testDotsAreRecenteredWhenFrameChanges {
    EllipsePageControl *c = [[EllipsePageControl alloc] init];
    c.numberOfPages = 3;
    c.frame = CGRectMake(0, 0, 200, 30);
    [c layoutIfNeeded];
    CGFloat contentWidth = 2 * (6 + 8) + 12;
    UIView *first = [c viewWithTag:1000];
    XCTAssertEqualWithAccuracy(first.frame.origin.x, (200 - contentWidth) / 2, 0.01);
    XCTAssertEqualWithAccuracy(first.frame.origin.y, (30 - 6) / 2, 0.01);
}

@end
