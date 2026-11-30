"""Stripe billing — TEST MODE stub. No real key, no real transaction.
When test keys are provided via secure input, swap in the stripe SDK here."""
import os
PLANS = {"trial": 0, "starter": 19, "pro": 39, "business": 99}  # EUR/month (hypothesis)
def create_checkout(plan="pro"):
    plan = (plan or "pro").lower()
    if plan not in PLANS: return {"ok": False, "error": "unknown_plan"}
    live = bool(os.getenv("STRIPE_TEST_KEY"))
    return {"ok": True, "plan": plan, "price_eur": PLANS[plan], "mode": "test",
            "checkout_url": f"https://checkout.stripe.test/session/{plan}" ,
            "stripe_configured": live, "note": "TEST-MODE stub; no real charge"}
