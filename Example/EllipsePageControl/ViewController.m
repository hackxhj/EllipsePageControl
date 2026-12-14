//
//  ViewController.m
//  EllipsePageControl
//
//  Created by cardlan_yuhuajun on 2017/7/26.
//  Copyright © 2017 cardlan. All rights reserved.
//

#import "ViewController.h"
#import "EllipsePageControl.h"

static const NSInteger kPageCount = 6;
static const CGFloat kPagerHeight = 150;

@interface ViewController () <UIScrollViewDelegate, EllipsePageControlDelegate>
@property (nonatomic, strong) NSArray<UIScrollView *> *scrollViews;
@property (nonatomic, strong) NSArray<EllipsePageControl *> *pageControls;
@end

@implementation ViewController

- (void)viewDidLoad {
    [super viewDidLoad];
    self.view.backgroundColor = [UIColor systemBackgroundColor];

    // 1. Default appearance, 2. wider selected dot, 3. wider dot with larger spacing,
    // 4. custom colors that react to the control event instead of the delegate.
    NSMutableArray *scrollViews = [NSMutableArray array];
    NSMutableArray *pageControls = [NSMutableArray array];
    for (NSInteger i = 0; i < 4; i++) {
        UIScrollView *scrollView = [[UIScrollView alloc] init];
        scrollView.pagingEnabled = YES;
        scrollView.showsHorizontalScrollIndicator = NO;
        scrollView.delegate = self;
        scrollView.tag = i;
        for (NSInteger page = 0; page < kPageCount; page++) {
            UILabel *label = [[UILabel alloc] init];
            label.text = [NSString stringWithFormat:@"Page %ld", (long)page + 1];
            label.textAlignment = NSTextAlignmentCenter;
            label.font = [UIFont preferredFontForTextStyle:UIFontTextStyleTitle2];
            label.backgroundColor = [UIColor colorWithHue:page / (CGFloat)kPageCount saturation:0.25 brightness:0.95 alpha:1];
            label.textColor = [UIColor blackColor];
            label.tag = 100 + page;
            [scrollView addSubview:label];
        }
        [self.view addSubview:scrollView];
        [scrollViews addObject:scrollView];

        EllipsePageControl *pageControl = [[EllipsePageControl alloc] init];
        pageControl.numberOfPages = kPageCount;
        pageControl.tag = i;
        [self.view addSubview:pageControl];
        [pageControls addObject:pageControl];
    }
    self.scrollViews = scrollViews;
    self.pageControls = pageControls;

    self.pageControls[0].delegate = self;

    self.pageControls[1].currentControlWidth = 30;
    self.pageControls[1].delegate = self;

    self.pageControls[2].currentControlSize = CGSizeMake(30, 6);
    self.pageControls[2].controlSpacing = 15;
    self.pageControls[2].delegate = self;

    self.pageControls[3].currentColor = [UIColor systemTealColor];
    self.pageControls[3].otherColor = [UIColor systemGray3Color];
    self.pageControls[3].otherControlSize = CGSizeMake(8, 8);
    self.pageControls[3].currentControlSize = CGSizeMake(24, 8);
    [self.pageControls[3] addTarget:self action:@selector(pageControlValueChanged:) forControlEvents:UIControlEventValueChanged];
}

- (void)viewDidLayoutSubviews {
    [super viewDidLayoutSubviews];

    CGFloat width = self.view.bounds.size.width;
    CGFloat top = self.view.safeAreaInsets.top + 10;
    CGFloat rowHeight = kPagerHeight + 30 + 20;
    for (NSInteger i = 0; i < (NSInteger)self.scrollViews.count; i++) {
        UIScrollView *scrollView = self.scrollViews[i];
        CGFloat y = top + i * rowHeight;
        NSInteger page = self.pageControls[i].currentPage;
        scrollView.frame = CGRectMake(0, y, width, kPagerHeight);
        scrollView.contentSize = CGSizeMake(width * kPageCount, kPagerHeight);
        for (NSInteger p = 0; p < kPageCount; p++) {
            [scrollView viewWithTag:100 + p].frame = CGRectMake(width * p, 0, width, kPagerHeight);
        }
        scrollView.contentOffset = CGPointMake(width * page, 0);
        self.pageControls[i].frame = CGRectMake(0, y + kPagerHeight, width, 30);
    }
}

- (void)scrollViewDidEndDecelerating:(UIScrollView *)scrollView {
    CGFloat width = scrollView.bounds.size.width;
    if (width <= 0) {
        return;
    }
    NSInteger page = (NSInteger)lround(scrollView.contentOffset.x / width);
    self.pageControls[scrollView.tag].currentPage = page;
}

#pragma mark EllipsePageControlDelegate

- (void)ellipsePageControlClick:(EllipsePageControl *)pageControl index:(NSInteger)clickIndex {
    UIScrollView *scrollView = self.scrollViews[pageControl.tag];
    CGFloat width = scrollView.bounds.size.width;
    [scrollView setContentOffset:CGPointMake(width * clickIndex, 0) animated:YES];
}

#pragma mark Target/action

- (void)pageControlValueChanged:(EllipsePageControl *)pageControl {
    UIScrollView *scrollView = self.scrollViews[pageControl.tag];
    CGFloat width = scrollView.bounds.size.width;
    [scrollView setContentOffset:CGPointMake(width * pageControl.currentPage, 0) animated:YES];
}

@end
