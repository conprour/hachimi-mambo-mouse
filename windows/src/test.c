#include <assert.h>
#include <stdio.h>
#include "player.h"

static void tick(Player *p) {
    int64_t last = p->deadline;
    advance(p, last);
    assert(p->deadline > last);
}

static void settle(Player *p) {
    for (int n = 0; !p->next && n < 4; ++n) tick(p);
    assert(p->next == 1 && p->frame == clips[p->action].steps[0].frame);
}

int main(void) {
    for (int style = 0; style < 2; ++style) {
        Player p = {.frame = -1, .classic = style};
        play(&p, idle(&p), 0);
        hover(&p, true, 1);
        settle(&p);
        assert(p.action == talk(&p));
        assert(clips[p.action].count == (style ? 118 : 107));
        for (int round = 0; round < 2; ++round) {
            int64_t start = p.deadline - clips[p.action].steps[0].delay;
            for (int i = 0; i < clips[talk(&p)].count; ++i) {
                assert(p.frame == clips[talk(&p)].steps[i].frame);
                Player copy = p;
                hover(&copy, false, p.deadline);
                settle(&copy);
                assert(copy.action == idle(&p));
                copy = p;
                click(&copy, p.deadline);
                settle(&copy);
                assert(copy.action == DANCE);
                click(&copy, copy.deadline);
                settle(&copy);
                assert(copy.action == talk(&p));
                tick(&p);
            }
            assert(p.next == 1 && p.deadline - clips[p.action].steps[0].delay - start == 13400);
        }
        click(&p, p.deadline);
        settle(&p);
        hover(&p, false, p.deadline);
        int64_t start = p.deadline - clips[DANCE].steps[0].delay;
        for (int i = 0; i < 167; ++i) {
            assert(p.action == DANCE && p.frame == clips[DANCE].steps[i].frame);
            Player copy = p;
            click(&copy, p.deadline);
            settle(&copy);
            assert(copy.action == idle(&p));
            if (i == 166) assert(p.deadline - start == 11140);
            tick(&p);
        }
        settle(&p);
        assert(p.action == idle(&p));
        toggleLoop(&p, p.deadline);
        settle(&p);
        for (int i = 0; i < 167; ++i) tick(&p);
        assert(p.action == DANCE && p.next == 1);
        drag(&p, true, p.deadline);
        assert(p.action == RUNNING_LEFT);
        drag(&p, false, p.deadline);
        assert(p.action == RUNNING_RIGHT);
        drop(&p, p.deadline);
        settle(&p);
        assert(p.action == DANCE);
        toggleLoop(&p, p.deadline);
        settle(&p);
        assert(p.action == idle(&p));
    }
    puts("Passed: both talks, timing, all interruptions, hover, dance, loop and drag.");
}
