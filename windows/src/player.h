#pragma once
#include <stdbool.h>
#include <stdint.h>
#include "frames.h"

typedef struct {
    enum Action action;
    int frame, next, bridgeFrom, bridgeIndex;
    bool classic, hovering, dragging, loop, pendingFade;
    int fadeFrom;
    int64_t fadeStart, deadline;
} Player;

static enum Action idle(const Player *p) { return p->classic ? CLASSICIDLE : ORIGINALIDLE; }
static enum Action talk(const Player *p) { return p->classic ? CLASSICSPEECH : ORIGINALSPEECH; }
static enum Action rest(const Player *p) { return p->hovering ? talk(p) : idle(p); }

static void play(Player *p, enum Action action, int64_t now);
static void advance(Player *p, int64_t now) {
    if (p->deadline < now - 10) p->deadline = now - 10;
    if (p->bridgeFrom >= 0) {
        const Picture *source = pictures + p->bridgeFrom;
        if (p->bridgeIndex < source->count) {
            p->frame = source->bridge[p->bridgeIndex++];
            p->deadline += 72;
            return;
        }
        p->bridgeFrom = -1;
    }
    const Clip *clip = clips + p->action;
    if (p->next == clip->count) {
        if (p->action != idle(p) && !p->dragging && !(p->action == DANCE && p->loop)
            && !(p->action == talk(p) && p->hovering)) {
            play(p, rest(p), now);
            return;
        }
        p->next = 0;
    }
    if (p->pendingFade) {
        p->pendingFade = false;
        p->fadeFrom = p->frame;
        p->fadeStart = now;
    }
    Step step = clip->steps[p->next++];
    p->frame = step.frame;
    p->deadline += step.delay * (p->action == idle(p) ? 3 : 1);
}

static void play(Player *p, enum Action action, int64_t now) {
    p->bridgeFrom = p->dragging ? -1 : p->frame;
    p->bridgeIndex = p->next = 0;
    p->fadeFrom = -1;
    p->pendingFade = p->bridgeFrom >= 0 && ((action == DANCE) != (p->action == DANCE));
    p->action = action;
    p->deadline = now;
    if (p->bridgeFrom >= 0 && pictures[p->bridgeFrom].count) p->deadline += 45;
    else advance(p, now);
}

static void hover(Player *p, bool inside, int64_t now) {
    if (p->hovering == inside) return;
    p->hovering = inside;
    if (p->dragging || p->action == DANCE) return;
    if (inside && p->action != talk(p)) play(p, talk(p), now);
    if (!inside && p->action == talk(p)) play(p, idle(p), now);
}

static void click(Player *p, int64_t now) {
    p->loop = false;
    play(p, p->action == DANCE ? rest(p) : DANCE, now);
}

static void drag(Player *p, bool left, int64_t now) {
    enum Action direction = left ? RUNNING_LEFT : RUNNING_RIGHT;
    if (!p->dragging || p->action != direction) {
        p->dragging = true;
        play(p, direction, now);
    }
}

static void drop(Player *p, int64_t now) {
    p->dragging = false;
    play(p, p->loop ? DANCE : rest(p), now);
}

static void toggleLoop(Player *p, int64_t now) {
    p->loop = !p->loop;
    play(p, p->loop ? DANCE : rest(p), now);
}
