//
//  EllipsePageControl.m
//  EllipsePageControl
//
//  Created by cardlan_yuhuajun on 2017/7/26.
//  Copyright © 2017 cardlan. All rights reserved.
//

#import "EllipsePageControl.h"

static const NSInteger kDotTagBase = 1000;
static const NSInteger kBackgroundImageTag = 1234;

@implementation EllipsePageControl {
    CGSize _laidOutSize;
}

- (instancetype)initWithFrame:(CGRect)frame {
    if (self = [super initWithFrame:frame]) {
        [self initialize];
    }
    return self;
}

- (instancetype)initWithCoder:(NSCoder *)coder {
    if (self = [super initWithCoder:coder]) {
        [self initialize];
    }
    return self;
}

- (void)initialize {
    self.backgroundColor = [UIColor clearColor];
    _numberOfPages = 0;
    _currentPage = 0;
    _laidOutSize = self.bounds.size;
    _otherControlSize = CGSizeMake(6, 6);
    _currentControlSize = CGSizeMake(12, 6);
    _controlSpacing = 8;
    _otherColor = [EllipsePageControl defaultOtherColor];
    _currentColor = [EllipsePageControl defaultCurrentColor];

    self.isAccessibilityElement = YES;
    self.accessibilityTraits = UIAccessibilityTraitAdjustable;
    self.accessibilityLabel = NSLocalizedString(@"Page control", @"Accessibility label of EllipsePageControl");
}

+ (UIColor *)defaultOtherColor {
    return [UIColor systemGrayColor];
}

+ (UIColor *)defaultCurrentColor {
    return [UIColor systemOrangeColor];
}

#pragma mark - Properties

- (void)setOtherColor:(UIColor *)otherColor {
    UIColor *newColor = otherColor ?: [EllipsePageControl defaultOtherColor];
    if (![newColor isEqual:_otherColor]) {
        _otherColor = newColor;
        [self createPointView];
    }
}

- (void)setCurrentColor:(UIColor *)currentColor {
    UIColor *newColor = currentColor ?: [EllipsePageControl defaultCurrentColor];
    if (![newColor isEqual:_currentColor]) {
        _currentColor = newColor;
        [self createPointView];
    }
}

- (void)setCurrentControlSize:(CGSize)currentControlSize {
    if (!CGSizeEqualToSize(currentControlSize, _currentControlSize)) {
        _currentControlSize = currentControlSize;
        [self createPointView];
    }
}

- (CGFloat)currentControlWidth {
    return _currentControlSize.width;
}

- (void)setCurrentControlWidth:(CGFloat)currentControlWidth {
    self.currentControlSize = CGSizeMake(currentControlWidth, _currentControlSize.height);
}

- (void)setOtherControlSize:(CGSize)otherControlSize {
    if (!CGSizeEqualToSize(otherControlSize, _otherControlSize)) {
        _otherControlSize = otherControlSize;
        [self createPointView];
    }
}

- (void)setControlSpacing:(CGFloat)controlSpacing {
    if (_controlSpacing != controlSpacing) {
        _controlSpacing = controlSpacing;
        [self createPointView];
    }
}

- (void)setCurrentBkImg:(UIImage *)currentBkImg {
    if (_currentBkImg != currentBkImg) {
        _currentBkImg = currentBkImg;
        [self createPointView];
    }
}

- (void)setNumberOfPages:(NSInteger)page {
    page = MAX(page, 0);
    if (_numberOfPages == page) {
        return;
    }
    _numberOfPages = page;
    if (_currentPage >= page) {
        _currentPage = MAX(page - 1, 0);
    }
    [self createPointView];
}

- (void)setCurrentPage:(NSInteger)currentPage {
    if (currentPage < 0 || currentPage >= _numberOfPages) {
        return;
    }

    if ([self.delegate respondsToSelector:@selector(ellipsePageControlClick:index:)]) {
        [self.delegate ellipsePageControlClick:self index:currentPage];
    }

    if (_currentPage == currentPage) {
        return;
    }

    [self exchangeCurrentView:_currentPage new:currentPage];
    _currentPage = currentPage;
    UIAccessibilityPostNotification(UIAccessibilityAnnouncementNotification, self.accessibilityValue);
}

- (void)layoutSubviews {
    [super layoutSubviews];
    // Re-center the dots whenever the control is resized (frame change, Auto Layout, rotation).
    if (!CGSizeEqualToSize(_laidOutSize, self.bounds.size)) {
        _laidOutSize = self.bounds.size;
        [self createPointView];
    }
}

#pragma mark - Layout

- (void)clearView {
    [self.subviews makeObjectsPerformSelector:@selector(removeFromSuperview)];
}

- (UIView *)dotViewWithFrame:(CGRect)frame page:(NSInteger)page color:(UIColor *)color {
    UIView *dot = [[UIView alloc] initWithFrame:frame];
    dot.layer.cornerRadius = frame.size.height / 2;
    dot.tag = page + kDotTagBase;
    dot.backgroundColor = color;
    dot.userInteractionEnabled = YES;
    UITapGestureRecognizer *tap = [[UITapGestureRecognizer alloc] initWithTarget:self action:@selector(clickAction:)];
    [dot addGestureRecognizer:tap];
    return dot;
}

- (void)createPointView {
    [self clearView];
    if (_numberOfPages <= 0) {
        return;
    }

    // Center the dots inside the control.
    CGFloat startX = 0;
    CGFloat startY = 0;
    CGFloat mainWidth = (_numberOfPages - 1) * (_otherControlSize.width + _controlSpacing) + _currentControlSize.width;
    if (self.frame.size.width >= mainWidth) {
        startX = (self.frame.size.width - mainWidth) / 2;
    }
    if (self.frame.size.height >= _otherControlSize.height) {
        startY = (self.frame.size.height - _otherControlSize.height) / 2;
    }

    for (NSInteger page = 0; page < _numberOfPages; page++) {
        if (page == _currentPage) {
            CGRect frame = CGRectMake(startX, startY, _currentControlSize.width, _currentControlSize.height);
            UIView *currentDot = [self dotViewWithFrame:frame page:page color:_currentColor];
            [self addSubview:currentDot];
            startX = CGRectGetMaxX(currentDot.frame) + _controlSpacing;

            if (_currentBkImg) {
                currentDot.backgroundColor = [UIColor clearColor];
                UIImageView *bkImg = [[UIImageView alloc] initWithFrame:currentDot.bounds];
                bkImg.tag = kBackgroundImageTag;
                bkImg.image = _currentBkImg;
                [currentDot addSubview:bkImg];
            }
        } else {
            CGRect frame = CGRectMake(startX, startY, _otherControlSize.width, _otherControlSize.height);
            UIView *otherDot = [self dotViewWithFrame:frame page:page color:_otherColor];
            [self addSubview:otherDot];
            startX = CGRectGetMaxX(otherDot.frame) + _controlSpacing;
        }
    }
}

/// Animates the selected indicator from the old page to the new page.
- (void)exchangeCurrentView:(NSInteger)old new:(NSInteger)new {
    UIView *oldSelect = [self viewWithTag:kDotTagBase + old];
    CGRect mpSelect = oldSelect.frame;

    UIView *newSelect = [self viewWithTag:kDotTagBase + new];
    CGRect newTemp = newSelect.frame;

    if (_currentBkImg) {
        [[oldSelect viewWithTag:kBackgroundImageTag] removeFromSuperview];

        newSelect.backgroundColor = [UIColor clearColor];
        UIImageView *bkImg = [[UIImageView alloc] initWithFrame:CGRectMake(0, 0, mpSelect.size.width, mpSelect.size.height)];
        bkImg.tag = kBackgroundImageTag;
        bkImg.image = _currentBkImg;
        [newSelect addSubview:bkImg];
    }
    oldSelect.backgroundColor = _otherColor;
    if (!_currentBkImg) {
        newSelect.backgroundColor = _currentColor;
    }

    CGFloat widthDelta = _currentControlSize.width - _otherControlSize.width;
    [UIView animateWithDuration:0.3 animations:^{
        CGFloat lx = mpSelect.origin.x;
        if (new < old) {
            lx += widthDelta;
        }
        oldSelect.frame = CGRectMake(lx, mpSelect.origin.y, self.otherControlSize.width, self.otherControlSize.height);

        CGFloat mx = newTemp.origin.x;
        if (new > old) {
            mx -= widthDelta;
        }
        newSelect.frame = CGRectMake(mx, newTemp.origin.y, self.currentControlSize.width, self.currentControlSize.height);

        // Moving right past several dots: shift the skipped dots to the left.
        if (new - old > 1) {
            for (NSInteger t = old + 1; t < new; t++) {
                UIView *skipped = [self viewWithTag:kDotTagBase + t];
                skipped.frame = CGRectMake(skipped.frame.origin.x - widthDelta, skipped.frame.origin.y, self.otherControlSize.width, self.otherControlSize.height);
            }
        }
        // Moving left past several dots: shift the skipped dots to the right.
        if (new - old < -1) {
            for (NSInteger t = new + 1; t < old; t++) {
                UIView *skipped = [self viewWithTag:kDotTagBase + t];
                skipped.frame = CGRectMake(skipped.frame.origin.x + widthDelta, skipped.frame.origin.y, self.otherControlSize.width, self.otherControlSize.height);
            }
        }
    }];
}

#pragma mark - Actions

- (void)clickAction:(UITapGestureRecognizer *)recognizer {
    NSInteger index = recognizer.view.tag - kDotTagBase;
    [self setCurrentPage:index];
    [self sendActionsForControlEvents:UIControlEventValueChanged];
}

#pragma mark - Accessibility

- (NSString *)accessibilityValue {
    NSString *format = NSLocalizedString(@"Page %ld of %ld", @"Accessibility value of EllipsePageControl");
    return [NSString stringWithFormat:format, (long)(_currentPage + 1), (long)_numberOfPages];
}

- (void)accessibilityIncrement {
    if (_currentPage + 1 < _numberOfPages) {
        [self setCurrentPage:_currentPage + 1];
        [self sendActionsForControlEvents:UIControlEventValueChanged];
    }
}

- (void)accessibilityDecrement {
    if (_currentPage > 0) {
        [self setCurrentPage:_currentPage - 1];
        [self sendActionsForControlEvents:UIControlEventValueChanged];
    }
}

@end
