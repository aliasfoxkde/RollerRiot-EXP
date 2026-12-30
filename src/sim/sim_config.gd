class_name SimConfig
## LOCKED. Every gameplay number lives here. Do not copy these values into other files.

const DT := 1.0 / 60.0

# Arena (metres). Sim coordinates: Vector2(x, y) = world (X, Z).
const HALF_WIDTH := 15.0
const HALF_LENGTH := 25.0
const CORNER_RADIUS := 8.0
const SKATER_RADIUS := 0.6
const ZONE_OFFSET := 17.0   # Team 0 attacks +y, team 1 attacks -y
const ZONE_RADIUS := 6.0

# Movement
const TOP_SPEED := 11.0
const ACCEL := 22.0
const FRICTION := 5.0
const BRAKE := 30.0
const GRIP := 4.0
const STUN_DRAG := 3.0
const BOOST_SPEED_MULT := 1.45
const BOOST_ACCEL_MULT := 1.5
const BOOST_DRAIN := 35.0
const BOOST_RECHARGE := 12.0
const BOOST_MAX := 100.0

# Ball
const PICKUP_RADIUS := 1.2
const CARRY_DISTANCE := 0.7
const PASS_SPEED := 24.0
const CATCH_RADIUS := 1.0
const INTERCEPT_RADIUS := 0.8
const FLIGHT_TIMEOUT := 1.5
const FREE_BALL_DRAG := 8.0
const CATCH_PROTECT := 0.6    # carrier cannot be pushed for this long after gaining the ball
const DROP_LOCKOUT := 0.8     # a pushed carrier cannot pick the ball up again for this long

# Contact
const PUSH_RANGE := 2.0
const PUSH_CONE_DOT := 0.2
const PUSH_COOLDOWN := 2.0
const PUSH_STUN := 0.6
const PUSH_KNOCKBACK := 9.0
const PUSH_BALL_SPEED := 6.0
const GUARD_RECOVER := 4.0   # a carrier's guard comes back this long after it is broken
const GUARD_KNOCKBACK := 3.0 # knockback from the hit that only breaks guard
const EVADE_TIME := 0.4
const EVADE_COOLDOWN := 3.0

# Match
const HOLD_SECONDS := 2.5
const TARGET_SCORE := 5
const MATCH_SECONDS := 180.0
const OVERTIME_SECONDS := 90.0
const KICKOFF_SECONDS := 3.0
const GOAL_PAUSE_SECONDS := 2.0

# AI
const AI_MIN_CARRY := 1.0     # AI never passes before holding the ball this long

# Roles, indexed by id % 5: Jammer, Enforcer, Playmaker, Blocker, Flex
const ROLE_NAMES := ["Jammer", "Enforcer", "Playmaker", "Blocker", "Flex"]
const ROLE_SPEED := [1.08, 0.95, 1.0, 0.95, 1.0]
const ROLE_ACCEL := [1.1, 0.95, 1.0, 1.0, 1.0]
const ROLE_PUSH := [0.9, 1.2, 1.0, 1.1, 1.0]
const ROLE_CATCH := [1.0, 1.0, 1.2, 0.95, 1.0]
