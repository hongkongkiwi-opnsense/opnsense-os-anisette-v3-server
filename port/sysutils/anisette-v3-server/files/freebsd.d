module provision.compat.freebsd;

version (FreeBSD):

import core.stdc.errno;
import core.stdc.stdlib;
import core.stdc.string;
import core.sys.posix.fcntl;
import core.sys.posix.sys.stat;
import core.sys.posix.sys.time;
import core.sys.posix.unistd;

import std.conv : octal;

import provision.compat.general;

import std_edit.linux_stat;

template traceCall(alias U) {
    import std.traits;
    import slf4d;
    extern(C) auto ref traceCall(Parameters!U params) @sysv {
        getLogger().traceF!"CALL // %s"(__traits(identifier, U));
        return U(params);
    }
}

extern(C) ref int __errno_location_hook() @sysv {
    import slf4d;
    getLogger().traceF!"CALL // errno: %d"(errno());
    errno = 0;
    return errno();
}

alias __errno_location = traceCall!(__errno_location_hook);
alias strncpy = traceCall!(core.stdc.string.strncpy);
alias malloc = core.stdc.stdlib.malloc;
alias free = core.stdc.stdlib.free;
alias gettimeofday = traceCall!(core.sys.posix.sys.time.gettimeofday);
alias close = traceCall!(core.sys.posix.unistd.close);
alias read = traceCall!(core.sys.posix.unistd.read);
alias write = traceCall!(core.sys.posix.unistd.write);
alias mkdir = traceCall!(core.sys.posix.sys.stat.mkdir);
alias chmod = traceCall!(core.sys.posix.sys.stat.chmod);
alias ftruncate = traceCall!(core.sys.posix.unistd.ftruncate);
alias umask = traceCall!(core.sys.posix.sys.stat.umask);

extern(C) auto lstat_hooked(const(char)* path, stat_linux_t* out_) @sysv {
    stat_t st;
    auto ret = core.sys.posix.sys.stat.lstat(path, &st);
    *out_ = stat_linux_t();
    out_.st_dev = cast(typeof(out_.st_dev)) st.st_dev;
    out_.st_ino = cast(typeof(out_.st_ino)) st.st_ino;
    out_.st_mode = cast(typeof(out_.st_mode)) st.st_mode;
    out_.st_nlink = cast(typeof(out_.st_nlink)) st.st_nlink;
    out_.st_uid = cast(typeof(out_.st_uid)) st.st_uid;
    out_.st_gid = cast(typeof(out_.st_gid)) st.st_gid;
    out_.st_rdev = cast(typeof(out_.st_rdev)) st.st_rdev;
    out_.st_size = cast(typeof(out_.st_size)) st.st_size;
    out_.st_blksize = cast(typeof(out_.st_blksize)) st.st_blksize;
    out_.st_blocks = cast(typeof(out_.st_blocks)) st.st_blocks;
    version (X86_64) {
        out_.st_atime = cast(typeof(out_.st_atime)) st.st_atim.tv_sec;
        out_.st_atimensec = cast(typeof(out_.st_atimensec)) st.st_atim.tv_nsec;
        out_.st_mtime = cast(typeof(out_.st_mtime)) st.st_mtim.tv_sec;
        out_.st_mtimensec = cast(typeof(out_.st_mtimensec)) st.st_mtim.tv_nsec;
        out_.st_ctime = cast(typeof(out_.st_ctime)) st.st_ctim.tv_sec;
        out_.st_ctimensec = cast(typeof(out_.st_ctimensec)) st.st_ctim.tv_nsec;
    } else version (AArch64) {
        out_.st_atim.tv_sec = cast(typeof(out_.st_atim.tv_sec)) st.st_atim.tv_sec;
        out_.st_atim.tv_nsec = cast(typeof(out_.st_atim.tv_nsec)) st.st_atim.tv_nsec;
        out_.st_mtim.tv_sec = cast(typeof(out_.st_mtim.tv_sec)) st.st_mtim.tv_sec;
        out_.st_mtim.tv_nsec = cast(typeof(out_.st_mtim.tv_nsec)) st.st_mtim.tv_nsec;
        out_.st_ctim.tv_sec = cast(typeof(out_.st_ctim.tv_sec)) st.st_ctim.tv_sec;
        out_.st_ctim.tv_nsec = cast(typeof(out_.st_ctim.tv_nsec)) st.st_ctim.tv_nsec;
    }
    return ret;
}
alias lstat = traceCall!lstat_hooked;

extern(C) auto fstat_hooked(int fd, stat_linux_t* out_) @sysv {
    stat_t st;
    auto ret = core.sys.posix.sys.stat.fstat(fd, &st);
    *out_ = stat_linux_t();
    out_.st_dev = cast(typeof(out_.st_dev)) st.st_dev;
    out_.st_ino = cast(typeof(out_.st_ino)) st.st_ino;
    out_.st_mode = cast(typeof(out_.st_mode)) st.st_mode;
    out_.st_nlink = cast(typeof(out_.st_nlink)) st.st_nlink;
    out_.st_uid = cast(typeof(out_.st_uid)) st.st_uid;
    out_.st_gid = cast(typeof(out_.st_gid)) st.st_gid;
    out_.st_rdev = cast(typeof(out_.st_rdev)) st.st_rdev;
    out_.st_size = cast(typeof(out_.st_size)) st.st_size;
    out_.st_blksize = cast(typeof(out_.st_blksize)) st.st_blksize;
    out_.st_blocks = cast(typeof(out_.st_blocks)) st.st_blocks;
    version (X86_64) {
        out_.st_atime = cast(typeof(out_.st_atime)) st.st_atim.tv_sec;
        out_.st_atimensec = cast(typeof(out_.st_atimensec)) st.st_atim.tv_nsec;
        out_.st_mtime = cast(typeof(out_.st_mtime)) st.st_mtim.tv_sec;
        out_.st_mtimensec = cast(typeof(out_.st_mtimensec)) st.st_mtim.tv_nsec;
        out_.st_ctime = cast(typeof(out_.st_ctime)) st.st_ctim.tv_sec;
        out_.st_ctimensec = cast(typeof(out_.st_ctimensec)) st.st_ctim.tv_nsec;
    } else version (AArch64) {
        out_.st_atim.tv_sec = cast(typeof(out_.st_atim.tv_sec)) st.st_atim.tv_sec;
        out_.st_atim.tv_nsec = cast(typeof(out_.st_atim.tv_nsec)) st.st_atim.tv_nsec;
        out_.st_mtim.tv_sec = cast(typeof(out_.st_mtim.tv_sec)) st.st_mtim.tv_sec;
        out_.st_mtim.tv_nsec = cast(typeof(out_.st_mtim.tv_nsec)) st.st_mtim.tv_nsec;
        out_.st_ctim.tv_sec = cast(typeof(out_.st_ctim.tv_sec)) st.st_ctim.tv_sec;
        out_.st_ctim.tv_nsec = cast(typeof(out_.st_ctim.tv_nsec)) st.st_ctim.tv_nsec;
    }
    return ret;
}
alias fstat = traceCall!fstat_hooked;

extern(C) int open_hooked(const(char)* path, int oflag, int mode) @sysv {
    int flag = oflag & 3;

    if (oflag & octal!100) {
        flag |= O_CREAT;
    }
    if (oflag & octal!200) {
        flag |= O_EXCL;
    }
    if (oflag & octal!1000) {
        flag |= O_TRUNC;
    }
    if (oflag & octal!2000) {
        flag |= O_APPEND;
    }
    if (oflag & octal!4000) {
        flag |= O_NONBLOCK;
    }
    if (oflag & octal!2000000) {
        flag |= 0x00100000;
    }

    return core.sys.posix.fcntl.open(path, flag, mode);
}
alias open = traceCall!open_hooked;
