//
//  EllipsePageControl.h
//  EllipsePageControl
//
//  Created by cardlan_yuhuajun on 2017/7/26.
//  Copyright © 2017 cardlan. All rights reserved.
//

#import <UIKit/UIKit.h>

NS_ASSUME_NONNULL_BEGIN

@class EllipsePageControl;

@protocol EllipsePageControlDelegate <NSObject>

/// Called whenever the current page is set, either by a tap on a dot or programmatically.
- (void)ellipsePageControlClick:(EllipsePageControl *)pageControl index:(NSInteger)clickIndex;

@end

/// A page control whose selected indicator is a stretched "pill" (ellipse) instead of a round dot.
///
/// The control sends `UIControlEventValueChanged` when the user taps a dot, so it can be
/// used with target/action as well as with the delegate.
IB_DESIGNABLE
@interface EllipsePageControl : UIControl

/// Number of pages (dots).
@property (nonatomic) IBInspectable NSInteger numberOfPages;

/// Index of the selected page. Out-of-range values are ignored.
@property (nonatomic) IBInspectable NSInteger currentPage;

/// Size of the unselected dots. Default is 6 x 6.
@property (nonatomic) CGSize otherControlSize;

/// Size of the selected dot. Default is 12 x 6.
@property (nonatomic) CGSize currentControlSize;

/// Convenience accessor for the width of the selected dot (`currentControlSize.width`).
/// Use this to make the selected indicator wider or narrower. Default is 12.
@property (nonatomic) IBInspectable CGFloat currentControlWidth;

/// Spacing between dots. Default is 8.
@property (nonatomic) IBInspectable CGFloat controlSpacing;

/// Color of the unselected dots. Defaults to a dynamic system gray that adapts to Dark Mode.
@property (nonatomic, strong, null_resettable) IBInspectable UIColor *otherColor;

/// Color of the selected dot. Defaults to the dynamic system orange.
@property (nonatomic, strong, null_resettable) IBInspectable UIColor *currentColor;

/// Optional background image drawn inside the selected dot.
@property (nonatomic, strong, nullable) UIImage *currentBkImg;

@property (nonatomic, weak, nullable) id<EllipsePageControlDelegate> delegate;

@end

NS_ASSUME_NONNULL_END
