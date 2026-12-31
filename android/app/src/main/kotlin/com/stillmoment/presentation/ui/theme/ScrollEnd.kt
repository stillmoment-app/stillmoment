package com.stillmoment.presentation.ui.theme

import androidx.compose.ui.unit.Dp
import androidx.compose.ui.unit.dp

/**
 * Distance between the last row of a scrolling screen and the edge it ends at (the tab bar or
 * the system navigation), the same on every screen. Counterpart of iOS `scrollsBetweenBars()`.
 *
 * Belongs *inside* the scrolling content: as bottom `contentPadding` of a `LazyColumn`, or as
 * padding after `verticalScroll`. The scrolling container itself reaches up to the bars without
 * any padding of its own — otherwise content gets cut off in the middle of the background
 * instead of ending at the edge of the bar.
 */
val ScrollEndGap: Dp = 28.dp
