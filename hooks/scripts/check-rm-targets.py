#!/usr/bin/env python3
"""Check every `rm` in a shell command. Called by block-dangerous-bash.sh.

stdin: the command text. Exit 0 = allow, 2 = block (reason on stderr).

Blocks a recursive rm whose target is outside the current directory, and any rm
of a critical system path. It reads real option words, so `-conver` in a file
name such as save-conversation is not taken for `-r`.

The text is scanned as is, including quoted strings and heredocs, because those
can be executed too (bash -c, ssh, a heredoc fed to a shell). Mentioning such a
command in a string is therefore still blocked. A target that starts with a shell
variable other than $HOME cannot be resolved here and is allowed.
"""
import os
import re
import sys

CRITICAL = {'/', '/etc', '/usr', '/var', '/System', '/Applications', '/Library'}

# `rm` as a command word: not `confirm`, `--rm`, or `file.rm`.
RM = re.compile(r'(?<![\w.-])rm(?=[ \t])')
REDIRECT = re.compile(r'[ \t]*\d*(?:>>?|<)(?:&\d|[ \t]*[^\s;&|]+)')
WORD = re.compile(
    r'''[ \t]*((?:"(?:[^"\\]|\\.)*"|'[^']*'|\\.|[^\s;&|()<>`"'])+)''')


def words_after(text, pos):
    """Words of one command: stops at a newline, ; & | ( ) or a closing quote."""
    words = []
    while True:
        skip = REDIRECT.match(text, pos)
        if skip:
            pos = skip.end()
            continue
        word = WORD.match(text, pos)
        if not word:
            return words
        words.append(re.sub(r'\\(.)|["\']', r'\1', word.group(1)))
        pos = word.end()


def resolve(target, home, cwd):
    target = re.sub(r'^(?:~(?=/|$)|\$HOME\b|\$\{HOME\})', lambda _: home, target)
    if target.startswith('~'):  # ~user: another home directory
        return '/' + target
    # normpath keeps a leading double slash
    return re.sub(r'^//+', '/', os.path.normpath(os.path.join(cwd, target)))


def main():
    text = sys.stdin.read().replace('\\\n', ' ')
    home = os.path.expanduser('~')
    cwd = os.getcwd()
    for match in RM.finditer(text):
        recursive, targets, options = False, [], True
        for word in words_after(text, match.end()):
            if options and word == '--':
                options = False
            elif options and word.startswith('-') and word != '-':
                if word == '--recursive' or re.match(r'-[a-zA-Z]*[rR]', word):
                    recursive = True
            elif word:
                targets.append(resolve(word, home, cwd))
        for path in targets:
            if path in CRITICAL or path == home:
                print(f'BLOCKED: Deletion targeting critical system path ({path})',
                      file=sys.stderr)
                return 2
            if recursive and not path.startswith(cwd.rstrip('/') + '/'):
                print(f'BLOCKED: recursive rm outside project directory '
                      f'({path} not under {cwd})', file=sys.stderr)
                return 2
    return 0


sys.exit(main())
