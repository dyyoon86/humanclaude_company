#!/usr/bin/env python3
"""인간클로드 - Source Compiler (py -> pyc)"""
import compileall
import os
import shutil
import sys
from pathlib import Path


def compile_and_clean(source_dir, output_dir):
    """
    1. Copy source_dir to output_dir (overwrites if exists)
    2. Compile all .py to .pyc (legacy mode - .pyc next to .py, not in __pycache__)
    3. Delete all .py files, keep .pyc

    Returns True on success, exits with code 1 on failure.
    """
    source_dir = Path(source_dir)
    output_dir = Path(output_dir)

    # Validate source
    if not source_dir.is_dir():
        print(f"[오류] 소스 디렉터리를 찾을 수 없습니다: {source_dir}", file=sys.stderr)
        sys.exit(1)

    # Step 1: Copy
    print(f"  복사 중: {source_dir} -> {output_dir}")
    if output_dir.exists():
        shutil.rmtree(output_dir)
    shutil.copytree(source_dir, output_dir)
    print(f"  복사 완료")

    # Step 2: Compile with legacy=True
    # legacy=True puts .pyc next to .py (e.g. main.py -> main.pyc)
    # instead of inside __pycache__/main.cpython-3XX.pyc
    print(f"  컴파일 중: {output_dir}")
    success = compileall.compile_dir(
        str(output_dir),
        quiet=1,          # Suppress per-file output
        legacy=True,      # Output .pyc next to .py
        force=True,       # Recompile even if .pyc is up-to-date
        optimize=0,       # No optimization (keeps docstrings for safety)
    )

    if not success:
        print("[오류] 컴파일 실패! 소스에 문법 오류가 있을 수 있습니다.", file=sys.stderr)
        # List which files failed by trying individually
        failed = []
        for pyfile in output_dir.rglob('*.py'):
            try:
                import py_compile
                py_compile.compile(str(pyfile), doraise=True)
            except py_compile.PyCompileError as e:
                failed.append((pyfile, str(e)))
        if failed:
            print("\n실패한 파일들:", file=sys.stderr)
            for f, err in failed:
                print(f"  {f}: {err}", file=sys.stderr)
        sys.exit(1)

    # Step 3: Remove .py files, keep .pyc
    removed = 0
    kept = 0
    for root, dirs, files in os.walk(output_dir):
        # Skip __pycache__ directories - we use legacy mode so they shouldn't exist,
        # but clean them up if present
        dirs[:] = [d for d in dirs if d != '__pycache__']
        for f in files:
            filepath = os.path.join(root, f)
            if f.endswith('.py'):
                os.remove(filepath)
                removed += 1
            elif f.endswith('.pyc'):
                kept += 1

    # Also remove any __pycache__ dirs that might have been created
    for pycache in output_dir.rglob('__pycache__'):
        if pycache.is_dir():
            shutil.rmtree(pycache)

    print(f"[완료] {removed}개 .py 파일을 .pyc로 컴파일했습니다. (유지: {kept}개 .pyc)")
    return True


def verify_output(output_dir):
    """Verify no .py files remain and .pyc files exist."""
    output_dir = Path(output_dir)
    py_files = list(output_dir.rglob('*.py'))
    pyc_files = list(output_dir.rglob('*.pyc'))

    if py_files:
        print(f"[경고] 남은 .py 파일 ({len(py_files)}개):", file=sys.stderr)
        for f in py_files[:10]:
            print(f"  {f}", file=sys.stderr)
        return False

    if not pyc_files:
        print("[경고] .pyc 파일이 없습니다. 소스 파일이 있었나요?", file=sys.stderr)
        return False

    print(f"  검증 완료: {len(pyc_files)}개 .pyc 파일 확인됨")
    return True


def main():
    """
    Usage: compile_sources.py <source_dir> <output_dir>

    Compiles all .py files in source_dir to .pyc in output_dir,
    removing the original .py files from the output.
    """
    if len(sys.argv) != 3:
        print("사용법: compile_sources.py <소스_디렉터리> <출력_디렉터리>")
        print("예시:   compile_sources.py ..\\projects\\project-001\\src dist\\bundle\\app")
        sys.exit(1)

    source_dir = sys.argv[1]
    output_dir = sys.argv[2]

    print(f"\n[소스 컴파일]")
    print(f"  소스: {source_dir}")
    print(f"  출력: {output_dir}")
    print("-" * 50)

    compile_and_clean(source_dir, output_dir)
    verify_output(output_dir)

    print()


if __name__ == '__main__':
    main()
