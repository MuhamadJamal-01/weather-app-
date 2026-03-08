package com.example.haaac.ui

import androidx.compose.foundation.Canvas
import androidx.compose.foundation.background
import androidx.compose.foundation.layout.Arrangement
import androidx.compose.foundation.layout.Box
import androidx.compose.foundation.layout.Column
import androidx.compose.foundation.layout.Row
import androidx.compose.foundation.layout.Spacer
import androidx.compose.foundation.layout.fillMaxSize
import androidx.compose.foundation.layout.fillMaxWidth
import androidx.compose.foundation.layout.height
import androidx.compose.foundation.layout.padding
import androidx.compose.foundation.layout.size
import androidx.compose.foundation.layout.width
import androidx.compose.foundation.shape.CircleShape
import androidx.compose.foundation.shape.RoundedCornerShape
import androidx.compose.material3.MaterialTheme
import androidx.compose.material3.Surface
import androidx.compose.runtime.Composable
import androidx.compose.ui.Alignment
import androidx.compose.ui.Modifier
import androidx.compose.ui.graphics.Color
import androidx.compose.ui.graphics.Path
import androidx.compose.ui.graphics.StrokeCap
import androidx.compose.ui.graphics.StrokeJoin
import androidx.compose.ui.graphics.drawscope.Stroke
import androidx.compose.ui.tooling.preview.Preview
import androidx.compose.ui.unit.Dp
import androidx.compose.ui.unit.dp

@Composable
fun TaskListScreen(modifier: Modifier = Modifier) {
    Column(
        modifier = modifier
            .fillMaxSize()
            .background(Color.White)
            .padding(40.dp),
        verticalArrangement = Arrangement.spacedBy(32.dp),
        horizontalAlignment = Alignment.Start
    ) {
        TaskItem(
            circleColor = Color(0xFF7D83F1),
            barColor = Color(0xFFA988F2),
            circleSize = 120.dp,
            barHeight = 56.dp,
            barWidth = 240.dp,
            hasCheckmark = true
        )

        TaskItem(
            circleColor = Color(0xFF6AB2F9),
            barColor = Color(0xFF6AB2F9),
            circleSize = 56.dp,
            barHeight = 56.dp,
            barWidth = 260.dp,
            hasCheckmark = false
        )

        TaskItem(
            circleColor = Color(0xFFEE819B),
            barColor = Color(0xFFEE819B),
            circleSize = 56.dp,
            barHeight = 56.dp,
            barWidth = 250.dp,
            hasCheckmark = false
        )
    }
}

@Composable
fun TaskItem(
    circleColor: Color,
    barColor: Color,
    circleSize: Dp,
    barHeight: Dp,
    barWidth: Dp,
    hasCheckmark: Boolean,
    modifier: Modifier = Modifier
) {
    Row(
        modifier = modifier.fillMaxWidth(),
        verticalAlignment = Alignment.CenterVertically,
        horizontalArrangement = Arrangement.Start
    ) {
        Box(
            modifier = Modifier
                .size(circleSize)
                .background(color = circleColor, shape = CircleShape),
            contentAlignment = Alignment.Center
        ) {
            if (hasCheckmark) {
                CheckmarkIcon(
                    modifier = Modifier.size(circleSize * 0.5f),
                    color = Color.White
                )
            }
        }
        
        Spacer(modifier = Modifier.width(24.dp))
        
        Box(
            modifier = Modifier
                .height(barHeight)
                .width(barWidth)
                .background(color = barColor, shape = RoundedCornerShape(barHeight / 2))
        )
    }
}

@Composable
fun CheckmarkIcon(
    modifier: Modifier = Modifier,
    color: Color = Color.White
) {
    Canvas(modifier = modifier) {
        val width = size.width
        val height = size.height
        val path = Path().apply {
            moveTo(width * 0.15f, height * 0.5f)
            lineTo(width * 0.42f, height * 0.77f)
            lineTo(width * 0.85f, height * 0.28f)
        }
        drawPath(
            path = path,
            color = color,
            style = Stroke(
                width = 12.dp.toPx(),
                cap = StrokeCap.Round,
                join = StrokeJoin.Round
            )
        )
    }
}

@Preview(showBackground = true)
@Composable
fun TaskListScreenPreview() {
    MaterialTheme {
        Surface(color = Color.White) {
            TaskListScreen()
        }
    }
}
