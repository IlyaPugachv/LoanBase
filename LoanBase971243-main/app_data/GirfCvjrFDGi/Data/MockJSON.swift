import Foundation

enum MockJSON {
    static let summary = """
    {
      "periodLabel": "This Week",
      "totalSpent": 412.5,
      "ghostSpent": 455.0,
      "savings": 42.5,
      "categories": [
        {"id": "groceries", "name": "Groceries", "icon": "cart", "spent": 120.0, "ghost": 140.0, "trend": "down", "risk": "low"},
        {"id": "transport", "name": "Transport", "icon": "tram", "spent": 58.0, "ghost": 52.0, "trend": "up", "risk": "medium"},
        {"id": "eating", "name": "Eating Out", "icon": "fork.knife", "spent": 96.0, "ghost": 110.0, "trend": "down", "risk": "low"},
        {"id": "fun", "name": "Fun", "icon": "sparkles", "spent": 72.0, "ghost": 68.0, "trend": "up", "risk": "medium"},
        {"id": "health", "name": "Health", "icon": "heart", "spent": 38.5, "ghost": 42.0, "trend": "down", "risk": "low"},
        {"id": "home", "name": "Home", "icon": "house", "spent": 28.0, "ghost": 43.0, "trend": "down", "risk": "low"}
      ],
      "goals": [
        {"id": "goal1", "title": "Weekend Free", "target": 80.0, "progress": 0.62, "reward": "Coffee upgrade"},
        {"id": "goal2", "title": "Low-Transit Week", "target": 35.0, "progress": 0.45, "reward": "Playlist unlock"},
        {"id": "goal3", "title": "Calm Evenings", "target": 60.0, "progress": 0.74, "reward": "Movie night"}
      ],
      "actions": [
        {"id": "a1", "title": "Cook at home 2x", "detail": "Swap two lunches for home-made meals", "completed": false},
        {"id": "a2", "title": "Walk short trips", "detail": "Replace rides under 1 km", "completed": true},
        {"id": "a3", "title": "Set snack cap", "detail": "Limit quick bites to one per day", "completed": false}
      ]
    }
    """

    static let race = """
    {
      "periods": [
        {
          "id": "week",
          "title": "Week",
          "days": [
            {"id": "mon", "label": "Mon", "spent": 62.0, "ghost": 70.0},
            {"id": "tue", "label": "Tue", "spent": 58.0, "ghost": 64.0},
            {"id": "wed", "label": "Wed", "spent": 54.0, "ghost": 60.0},
            {"id": "thu", "label": "Thu", "spent": 68.0, "ghost": 62.0},
            {"id": "fri", "label": "Fri", "spent": 70.0, "ghost": 68.0},
            {"id": "sat", "label": "Sat", "spent": 56.0, "ghost": 61.0},
            {"id": "sun", "label": "Sun", "spent": 44.0, "ghost": 70.0}
          ]
        },
        {
          "id": "month",
          "title": "Month",
          "days": [
            {"id": "w1", "label": "W1", "spent": 320.0, "ghost": 340.0},
            {"id": "w2", "label": "W2", "spent": 298.0, "ghost": 315.0},
            {"id": "w3", "label": "W3", "spent": 355.0, "ghost": 330.0},
            {"id": "w4", "label": "W4", "spent": 280.0, "ghost": 360.0}
          ]
        }
      ]
    }
    """

    static let timeline = """
    {
      "events": [
        {"id": "e1", "title": "Market Run", "category": "Groceries", "amount": 34.5, "time": "2025-02-03T09:30:00Z", "impact": "positive"},
        {"id": "e2", "title": "Metro Pass", "category": "Transport", "amount": 22.0, "time": "2025-02-03T18:20:00Z", "impact": "neutral"},
        {"id": "e3", "title": "Dinner Out", "category": "Eating Out", "amount": 28.0, "time": "2025-02-04T20:15:00Z", "impact": "negative"},
        {"id": "e4", "title": "Yoga Class", "category": "Health", "amount": 16.0, "time": "2025-02-05T07:00:00Z", "impact": "positive"},
        {"id": "e5", "title": "Movie Night", "category": "Fun", "amount": 14.0, "time": "2025-02-05T21:40:00Z", "impact": "neutral"},
        {"id": "e6", "title": "Home Supplies", "category": "Home", "amount": 19.0, "time": "2025-02-06T17:10:00Z", "impact": "positive"}
      ]
    }
    """
}
