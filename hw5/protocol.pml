mtype = { IDLE, REQ, ACK, ERROR };
mtype phase = IDLE;

/* One edge of the P09 graph is one observable step. */
#define EDGE(src, dst) d_step { (phase == src) -> phase = dst }

active proctype Protocol() {
    do
    :: EDGE(IDLE, REQ)
#ifdef ALLOW_WAIT
    :: EDGE(REQ, REQ)
#endif
    :: EDGE(REQ, ACK)
    :: EDGE(ACK, IDLE)
    :: EDGE(ERROR, ERROR)
    od
}

#define idle  (phase == IDLE)
#define req   (phase == REQ)
#define ack   (phase == ACK)
#define error_state (phase == ERROR)

ltl no_error       { [] (!error_state) }
ltl request_first  { [] (idle -> ((!ack) W req)) }
ltl reset_first    { [] (ack -> ((!req) W idle)) }
ltl response       { [] (req -> <> ack) }
ltl ready_again    { [] (ack -> <> idle) }
