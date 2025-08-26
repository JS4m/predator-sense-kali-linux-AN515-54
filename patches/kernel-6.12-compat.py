#!/usr/bin/env python3
"""
Kernel 6.12 Compatibility Patcher for Linuwu-Sense
==================================================

This script applies compatibility patches to make Linuwu-Sense drivers
work with Linux kernel 6.12.x by adding wrapper functions and conditional
compilation directives.

Author: Community Contribution
License: GPL v3
"""

import re
import sys
import os
from pathlib import Path

def apply_kernel_6_12_patches(file_path):
    """Apply kernel 6.12 compatibility patches to linuwu_sense.c"""
    
    if not os.path.exists(file_path):
        print(f"Error: File {file_path} not found!")
        return False
    
    # Create backup
    backup_path = f"{file_path}.backup"
    if not os.path.exists(backup_path):
        os.system(f"cp {file_path} {backup_path}")
        print(f"Created backup: {backup_path}")
    
    # Read the original file
    with open(file_path, 'r') as f:
        content = f.read()
    
    print("Applying kernel 6.12 compatibility patches...")
    
    # Patch 1: Add wrapper functions for kernel 6.12
    wrapper_functions = '''
// Funciones wrapper para compatibilidad con kernel 6.12
static int acer_platform_profile_get_wrapper(struct platform_profile_handler *pprof,
                                            enum platform_profile_option *profile)
{
    return acer_predator_v4_platform_profile_get(NULL, profile);
}

static int acer_platform_profile_set_wrapper(struct platform_profile_handler *pprof,
                                            enum platform_profile_option profile)
{
    return acer_predator_v4_platform_profile_set(NULL, profile);
}'''
    
    # Find the right place to insert wrapper functions
    pattern1 = r'(#else\s*\n)(// Para kernel 6\.12 y anteriores, usamos la API antigua\s*\nstatic struct platform_profile_handler acer_platform_profile_handler;)'
    
    if not re.search(pattern1, content):
        # If pattern not found, insert after #else
        content = re.sub(
            r'(#else\s*\n)(// Para kernel 6\.12.*?\nstatic struct platform_profile_handler acer_platform_profile_handler;)',
            r'\1// Para kernel 6.12 y anteriores, usamos la API antigua\nstatic struct platform_profile_handler acer_platform_profile_handler;\n' + wrapper_functions,
            content,
            flags=re.DOTALL
        )
    
    # Patch 2: Fix platform_profile_notify call
    content = re.sub(
        r'platform_profile_notify\(platform_profile_device\);',
        '''#if LINUX_VERSION_CODE >= KERNEL_VERSION(6,13,0)
        platform_profile_notify(platform_profile_device);
#else
        platform_profile_notify();
#endif''',
        content
    )
    
    # Patch 3: Fix the platform profile setup function
    setup_pattern = r'(// Para kernel 6\.12, usamos la API antigua\s*\n)(.*?)(int err = platform_profile_register\(&acer_platform_profile_handler\);)'
    
    setup_replacement = r'''\1acer_platform_profile_handler.profile_get = acer_platform_profile_get_wrapper;
            acer_platform_profile_handler.profile_set = acer_platform_profile_set_wrapper;
            \3'''
    
    content = re.sub(setup_pattern, setup_replacement, content, flags=re.DOTALL)
    
    # Write the patched file
    with open(file_path, 'w') as f:
        f.write(content)
    
    print("✓ Kernel 6.12 compatibility patches applied successfully!")
    return True

def main():
    if len(sys.argv) != 2:
        print("Usage: python3 kernel-6.12-compat.py <path_to_linuwu_sense.c>")
        sys.exit(1)
    
    file_path = sys.argv[1]
    
    if apply_kernel_6_12_patches(file_path):
        print("Patching completed successfully!")
        sys.exit(0)
    else:
        print("Patching failed!")
        sys.exit(1)

if __name__ == "__main__":
    main()