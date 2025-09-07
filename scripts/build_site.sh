#!/bin/bash
# Course site build script
# Builds Jupyter Book and handles common build tasks

set -e

# Configuration
COURSE_DIR="course"
BUILD_DIR="_build"
LOG_FILE="build.log"

# Colors for output
RED='\033[0;31m'
GREEN='\033[0;32m'
BLUE='\033[0;34m'
YELLOW='\033[1;33m'
NC='\033[0m' # No Color

# Function to print colored output
print_status() {
    echo -e "${BLUE}=== $1 ===${NC}"
}

print_success() {
    echo -e "${GREEN}✅ $1${NC}"
}

print_warning() {
    echo -e "${YELLOW}⚠️  $1${NC}"
}

print_error() {
    echo -e "${RED}❌ $1${NC}"
}

# Function to check dependencies
check_dependencies() {
    print_status "Checking Dependencies"
    
    if ! command -v jupyter-book &> /dev/null; then
        print_error "jupyter-book not found. Install with: pip install jupyter-book"
        exit 1
    fi
    
    if ! command -v python &> /dev/null; then
        print_error "Python not found. Please install Python 3.9+"
        exit 1
    fi
    
    print_success "All dependencies found"
}

# Function to clean previous builds
clean_build() {
    if [ -d "$COURSE_DIR/$BUILD_DIR" ]; then
        print_status "Cleaning Previous Build"
        rm -rf "$COURSE_DIR/$BUILD_DIR"
        print_success "Build directory cleaned"
    fi
}

# Function to validate course structure
validate_structure() {
    print_status "Validating Course Structure"
    
    # Check required files
    required_files=("$COURSE_DIR/_config.yml" "$COURSE_DIR/_toc.yml" "$COURSE_DIR/index.md")
    
    for file in "${required_files[@]}"; do
        if [ ! -f "$file" ]; then
            print_error "Required file missing: $file"
            exit 1
        fi
    done
    
    # Check for .tags-finder.yaml files
    tag_files=$(find "$COURSE_DIR" -name ".tags-finder.yaml" | wc -l)
    print_success "Found $tag_files tag files"
    
    print_success "Course structure validated"
}

# Function to build the site
build_site() {
    print_status "Building Jupyter Book Site"
    
    # Capture build output
    if jupyter-book build "$COURSE_DIR" 2>&1 | tee "$LOG_FILE"; then
        print_success "Jupyter Book built successfully"
    else
        print_error "Build failed. Check $LOG_FILE for details"
        exit 1
    fi
}

# Function to post-build tasks
post_build_tasks() {
    print_status "Post-Build Tasks"
    
    # Copy additional resources if they exist
    if [ -d "$COURSE_DIR/figures" ]; then
        print_status "Copying figures"
        cp -r "$COURSE_DIR/figures" "$COURSE_DIR/$BUILD_DIR/html/" 2>/dev/null || true
        print_success "Figures copied"
    fi
    
    # Generate sitemap if needed
    if [ -f "scripts/generate_sitemap.py" ]; then
        print_status "Generating sitemap"
        python scripts/generate_sitemap.py
        print_success "Sitemap generated"
    fi
}

# Function to display results
display_results() {
    print_status "Build Complete"
    
    echo ""
    print_success "Site built successfully!"
    echo ""
    echo "📂 Build location: $COURSE_DIR/$BUILD_DIR/html/"
    echo "🌐 Open in browser: $COURSE_DIR/$BUILD_DIR/html/index.html"
    echo "📋 Build log: $LOG_FILE"
    
    if [ -f "$COURSE_DIR/$BUILD_DIR/html/index.html" ]; then
        echo ""
        echo "🚀 To serve locally:"
        echo "   cd $COURSE_DIR/$BUILD_DIR/html && python -m http.server 8000"
        echo "   Then open: http://localhost:8000"
    fi
}

# Main execution
main() {
    print_status "Starting Course Site Build"
    
    # Parse command line arguments
    CLEAN_FIRST=false
    VERBOSE=false
    SERVE=false
    
    while [[ $# -gt 0 ]]; do
        case $1 in
            --clean)
                CLEAN_FIRST=true
                shift
                ;;
            --verbose)
                VERBOSE=true
                shift
                ;;
            --serve)
                SERVE=true
                shift
                ;;
            --help)
                echo "Usage: $0 [OPTIONS]"
                echo ""
                echo "Options:"
                echo "  --clean     Clean build directory before building"
                echo "  --verbose   Show verbose output"
                echo "  --serve     Start local server after building"
                echo "  --help      Show this help message"
                exit 0
                ;;
            *)
                print_error "Unknown option: $1"
                exit 1
                ;;
        esac
    done
    
    # Execute build pipeline
    check_dependencies
    
    if [ "$CLEAN_FIRST" = true ]; then
        clean_build
    fi
    
    validate_structure
    build_site
    post_build_tasks
    display_results
    
    # Start local server if requested
    if [ "$SERVE" = true ]; then
        print_status "Starting Local Server"
        cd "$COURSE_DIR/$BUILD_DIR/html"
        print_success "Server starting at http://localhost:8000"
        python -m http.server 8000
    fi
}

# Run main function
main "$@"
