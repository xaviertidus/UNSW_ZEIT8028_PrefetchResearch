# Import modules for file handling, binary parsing, timestamp conversion, and command-line args
import os
import struct
import datetime
import sys
import logging
import binascii

# Set up logging for debug information
logging.basicConfig(level=logging.DEBUG, format='%(asctime)s - %(levelname)s - %(message)s')

# Valid Prefetch versions and magic values
VALID_VERSIONS = {17, 23, 26, 30}
VALID_MAGICS = {'SCCA', 'MAM'}

# Function to parse Prefetch header - Identifies header for forensic validation
def parse_prefetch_header(data):
    logging.debug("Parsing header of Prefetch file")
    try:
        # Dump first 8 bytes for debugging
        raw_header = binascii.hexlify(data[0:8]).decode('ascii')
        logging.debug(f"Raw header bytes: {raw_header}")
        version = struct.unpack('<I', data[0:4])[0]  # Version (DWORD)
        magic = data[4:8].decode('ascii', errors='ignore')  # Magic (4 bytes)
        if version not in VALID_VERSIONS or magic not in VALID_MAGICS:
            logging.error(f"Invalid header: Version={version}, Magic={magic}")
            return None, None
        logging.debug(f"Header parsed: Version={version}, Magic={magic}")
        return version, magic
    except Exception as e:
        logging.error(f"Failed to parse header: {e}")
        return None, None

# Function to extract timestamps from metrics section - Identifies timeline reconstruction
def extract_timestamps(data, offset, count):
    logging.debug(f"Extracting up to {min(8, count)} timestamps from offset {offset}")
    timestamps = []
    try:
        for i in range(min(8, count)):
            filetime = struct.unpack('<Q', data[offset + i * 8:offset + (i + 1) * 8])[0]
            # Validate FILETIME (2000-2025)
            if filetime < 116444736000000000 or filetime > 133048896000000000:
                logging.warning(f"Invalid timestamp at index {i}: {filetime}")
                continue
            dt = datetime.datetime(1601, 1, 1) + datetime.timedelta(microseconds=filetime // 10) - datetime.timedelta(seconds=10)
            timestamps.append(dt)
            logging.debug(f"Timestamp {i+1}: {dt}")
        return timestamps
    except Exception as e:
        logging.error(f"Failed to extract timestamps: {e}")
        return []

# Function to extract filename strings - Identifies associated resources, including user-specific paths
def extract_filenames(data, offset, length):
    logging.debug(f"Extracting filenames from offset {offset}, length {length}")
    try:
        strings = data[offset:offset + length].decode('utf-16-le', errors='ignore').split('\x00')
        relevant = [s for s in strings if s and ('z5626926' in s.lower() or 'company-secret-video.mp4' in s.lower() or 'resume.docx.ps1' in s.lower())]
        logging.debug(f"Found relevant filenames: {relevant}")
        return relevant
    except Exception as e:
        logging.error(f"Failed to extract filenames: {e}")
        return []

# Main function to inspect Prefetch files in directory - Identifies full analysis workflow
def inspect_prefetch(prefetch_dir):
    logging.debug(f"Checking directory: {prefetch_dir}")
    if not os.path.exists(prefetch_dir):
        logging.error(f"Directory {prefetch_dir} does not exist")
        return {}
    
    # List directory contents for debugging
    try:
        files = os.listdir(prefetch_dir)
        logging.debug(f"Directory contents: {files}")
        for f in files:
            if f.endswith('.pf'):
                file_path = os.path.join(prefetch_dir, f)
                logging.debug(f"File size of {f}: {os.path.getsize(file_path)} bytes")
    except Exception as e:
        logging.error(f"Failed to list directory: {e}")
        return {}

    findings = {}
    for filename in files:
        if filename.endswith('.pf') and ('msedge' in filename.lower() or 'powershell' in filename.lower()):
            file_path = os.path.join(prefetch_dir, filename)
            logging.debug(f"Processing file: {file_path}")
            try:
                with open(file_path, 'rb') as f:
                    data = f.read()
                    version, magic = parse_prefetch_header(data)
                    if version is None:
                        logging.warning(f"Skipping {filename} due to header parsing failure")
                        continue
                    # Adjust offsets for v30 (Windows 11, compressed)
                    file_info_offset = 0xE0 if version >= 30 else 0x54
                    if len(data) < file_info_offset + 4:
                        logging.error(f"File {filename} too small for File Info section")
                        continue
                    run_count = struct.unpack('<I', data[file_info_offset:file_info_offset + 4])[0]
                    timestamp_offset = file_info_offset + 4
                    timestamps = extract_timestamps(data, timestamp_offset, run_count)
                    name_offset = 0x10
                    exe_name = data[name_offset:name_offset + 60].decode('utf-16-le', errors='ignore').split('\x00')[0]
                    # Adjust string offset for compressed v30 files
                    string_offset = len(data) - 2048 if len(data) > 2048 else 0x1000
                    filenames = extract_filenames(data, string_offset, 1024)
                    findings[filename] = {
                        'version': version,
                        'magic': magic,
                        'run_count': run_count,
                        'timestamps': timestamps,
                        'executable': exe_name,
                        'filenames': filenames
                    }
                    logging.debug(f"Successfully processed {filename}")
            except Exception as e:
                logging.error(f"Failed to process {file_path}: {e}")
    return findings

# Execute and print results for validation
if __name__ == "__main__":
    if len(sys.argv) != 2:
        print("Usage: python3 prefetch_inspector.py <prefetch_directory>")
        sys.exit(1)
    
    prefetch_dir = sys.argv[1]
    logging.info(f"Starting Prefetch analysis for directory: {prefetch_dir}")
    results = inspect_prefetch(prefetch_dir)
    
    if not results:
        logging.warning("No valid Prefetch files found")
    else:
        for file, details in results.items():
            print(f"File: {file}")
            print(f"Version: {details['version']}, Magic: {details['magic']}")
            print(f"Run Count: {details['run_count']}")
            print(f"Timestamps: {details['timestamps']}")
            print(f"Executable: {details['executable']}")
            print(f"Related Files: {details['filenames']}\n")
        logging.info("Prefetch analysis completed")

