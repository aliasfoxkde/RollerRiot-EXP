class_name MatchState
extends RefCounted

enum Phase { KICKOFF, PLAY, GOAL, FINISHED }

var phase: Phase = Phase.KICKOFF
var phase_time := SimConfig.KICKOFF_SECONDS
var clock := SimConfig.MATCH_SECONDS
var overtime := false
var score: Array[int] = [0, 0]
var hold := 0.0
var hold_id := -1