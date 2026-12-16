# LUMORA API Integration Notes

## Post-Order Mini-Game (Glow Match)

### 1. Start Session
- **Endpoint**: `POST /api/v1/game/sessions`
- **Request**: `{ "orderId": "LM-4821" }`
- **Response**:
  ```json
  {
    "sessionId": "gs_LM-4821_918273",
    "orderId": "LM-4821",
    "cardPairIds": [0, 3, 1, 5, 2, 4, 0, 2, 5, 1, 4, 3],
    "timeLimitSeconds": 30,
    "maxMoves": 12
  }
  ```

### 2. Submit Result (Idempotent by `orderId` & `sessionId`)
- **Endpoint**: `POST /api/v1/game/results`
- **Request**: `{ "sessionId": "gs_LM-4821_918273", "pairsFound": 6, "movesUsed": 9, "secondsUsed": 18 }`
- **Response**:
  ```json
  {
    "sessionId": "gs_LM-4821_918273",
    "orderId": "LM-4821",
    "pairsFound": 6,
    "movesUsed": 9,
    "secondsUsed": 18,
    "reward": {
      "points": 100,
      "title": "You won 100 GLOW points!",
      "couponCode": "GLOW100"
    }
  }
  ```


## Post-Order Rewards

### Grant Order Reward
`POST /orders/{orderId}/reward`

Request:
```json
{
  "orderTotal": 1200.0,
  "isFirstOrder": false
}
```

Response (`200 OK`):
```json
{
  "orderId": "ORD-1001",
  "points": 120,
  "currencyValue": 12.0,
  "pendingUntil": "2026-12-22T00:00:00Z",
  "couponCode": "LUMORA10",
  "couponDiscount": 10,
  "couponExpiry": "2026-12-22T00:00:00Z",
  "isRevealed": false
}
```

### Mark Reward Revealed
`PATCH /orders/{orderId}/reward/reveal`

Response (`200 OK`):
```json
{
  "orderId": "ORD-1001",
  "isRevealed": true
}
```


## Post-Order Scratch Card Game

### Start Scratch Session
`POST /orders/{orderId}/game/scratch/session`

Response (`200 OK`):
```json
{
  "sessionId": "SCR-9001",
  "prize": {
    "id": "pts_50",
    "label": "50 points",
    "points": 50,
    "couponCode": null,
    "illustrationKey": "star"
  }
}
```

### Confirm Scratch Reveal
`POST /game/scratch/{sessionId}/reveal`

Response (`200 OK`):
```json
{
  "orderId": "ORD-1001",
  "reward": {
    "title": "50 points",
    "points": 50,
    "couponCode": null
  }
}
```
