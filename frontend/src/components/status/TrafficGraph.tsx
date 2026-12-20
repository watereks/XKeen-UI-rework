import { IconArrowDown, IconArrowUp } from '@tabler/icons-react'

import { formatSpeed, TRAFFIC_HISTORY_SIZE, useTraffic, type TrafficSample } from '../../lib/traffic'
import { cn } from '../../lib/utils'

const WIDTH = TRAFFIC_HISTORY_SIZE - 1
const HEIGHT = 32
const MIN_SCALE = 128 * 1024

function linePoints(samples: TrafficSample[], key: keyof TrafficSample, max: number) {
  const offset = TRAFFIC_HISTORY_SIZE - samples.length
  return samples.map((s, i) => `${offset + i},${(HEIGHT - 1 - (s[key] / max) * (HEIGHT - 2)).toFixed(2)}`).join(' ')
}

export function TrafficGraph({
  port,
  secret,
  unix,
  className,
}: {
  port: string | null
  secret?: string | null
  unix?: string | null
  className?: string
}) {
  const samples = useTraffic(true, port, secret, unix)
  const current = samples.at(-1)
  const peak = samples.reduce((max, s) => Math.max(max, s.up, s.down), 0)
  const scale = Math.max(peak, MIN_SCALE)

  return (
    <div
      data-slot="traffic-graph"
      className={cn('bg-muted/40 flex items-center gap-3 rounded-lg border px-3 py-1.5', className)}
      title={`Пик за минуту: ${formatSpeed(peak)}`}
    >
      <div className="flex w-24 shrink-0 flex-col text-[11px] font-medium whitespace-nowrap tabular-nums">
        <span className="text-traffic-down flex items-center gap-1">
          <IconArrowDown className="size-3" aria-label="Download" />
          {current ? formatSpeed(current.down) : '—'}
        </span>
        <span className="text-muted-foreground flex items-center gap-1">
          <IconArrowUp className="size-3" aria-label="Upload" />
          {current ? formatSpeed(current.up) : '—'}
        </span>
      </div>
      <svg viewBox={`0 0 ${WIDTH} ${HEIGHT}`} preserveAspectRatio="none" className="h-8 min-w-0 flex-1" aria-hidden>
        <polyline
          points={linePoints(samples, 'up', scale)}
          fill="none"
          className="stroke-traffic-up"
          strokeWidth={1.25}
          strokeDasharray="3 2"
          vectorEffect="non-scaling-stroke"
        />
        <polyline
          points={linePoints(samples, 'down', scale)}
          fill="none"
          className="stroke-traffic-down"
          strokeWidth={1.5}
          vectorEffect="non-scaling-stroke"
        />
      </svg>
    </div>
  )
}
