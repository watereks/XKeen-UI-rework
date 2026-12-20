import { useEffect, useState } from 'react'

import { clashWsUrl } from './websocket'

export interface TrafficSample {
  up: number
  down: number
}

export const TRAFFIC_HISTORY_SIZE = 60

const RECONNECT_DELAY_MS = 2000
const EMPTY: TrafficSample[] = []

export function formatSpeed(bytesPerSecond: number) {
  const bits = bytesPerSecond * 8
  if (bits >= 1e9) return `${(bits / 1e9).toFixed(1)} Гбит/с`
  if (bits >= 1e6) return `${(bits / 1e6).toFixed(1)} Мбит/с`
  return `${Math.round(bits / 1e3)} Кбит/с`
}

/** Live throughput from the Mihomo `/traffic` stream, one sample per second. */
export function useTraffic(enabled: boolean, port: string | null, secret?: string | null, unix?: string | null) {
  const [samples, setSamples] = useState<TrafficSample[]>(EMPTY)

  useEffect(() => {
    if (!enabled || (!port && !unix)) return

    let ws: WebSocket | null = null
    let reconnectTimer: ReturnType<typeof setTimeout> | undefined
    let disposed = false

    const close = () => {
      clearTimeout(reconnectTimer)
      if (!ws) return
      ws.onmessage = ws.onclose = ws.onerror = null
      ws.close()
      ws = null
    }

    const connect = () => {
      close()
      if (disposed || document.visibilityState !== 'visible') return
      ws = new WebSocket(clashWsUrl(port ?? '', 'traffic', secret, unix))
      ws.onmessage = (event) => {
        try {
          const { up, down } = JSON.parse(event.data) as Partial<TrafficSample>
          if (typeof up !== 'number' || typeof down !== 'number') return
          setSamples((prev) => [...prev.slice(1 - TRAFFIC_HISTORY_SIZE), { up, down }])
        } catch {
          return
        }
      }
      ws.onerror = () => ws?.close()
      ws.onclose = () => {
        setSamples(EMPTY)
        reconnectTimer = setTimeout(connect, RECONNECT_DELAY_MS)
      }
    }

    // A hidden tab drops the stream so the graph never joins samples across a gap.
    const onVisibilityChange = () => {
      if (document.visibilityState === 'visible') connect()
      else {
        close()
        setSamples(EMPTY)
      }
    }

    document.addEventListener('visibilitychange', onVisibilityChange)
    connect()

    return () => {
      disposed = true
      document.removeEventListener('visibilitychange', onVisibilityChange)
      close()
      setSamples(EMPTY)
    }
  }, [enabled, port, secret, unix])

  return samples
}
