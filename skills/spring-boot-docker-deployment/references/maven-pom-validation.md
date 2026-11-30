# Maven POM Validation Patterns for Spring Boot Projects

## Problem Statements

### 1. "Non-parseable POM" errors

**Error message**: 
```
[ERROR] Non-parseable POM d:\Proyecto\CivicWorksPlatform\backend\pom.xml: end tag name </dependencyManagement> must match start tag name <dependencies> from line 114 (position: TEXT seen ...</dependency>\n    </dependencyManagement>...@line 126,column 28)
```

### 2. "Unrecognised tag" errors
```
[ERROR] Unrecognised tag: 'dependencyManagement' (position: START_TAG seen ...</dependencies>...\n    <dependencyManagement>...@line 123, column 27)
```

## Root Causes

The most common issues are:

1. **Mismatched parent-child dependency sections in POM**
   - Using `<dependencies>` when `<dependencyManagement>` expects closing with `</dependencyManagement>`
   - Incorrect XML nesting structure
   - Missing closing tags before opening new sections

2. **Improper Dependency Management Scoping**
   ```xml
   <dependencyManagement>
       <dependencies>  <!-- Correct: child element -->
           ...
       </dependencies>  <!-- Required child element -->
   </dependencyManagement>
   
   <!-- Incorrect: missing nested dependencies section -->
   <dependencyManagement>
       <dependency>...</dependency>  <!-- Error! -->
       <!-- This goes in <dependencies>, not directly under <dependencyManagement> -->
   </dependencyManagement>
   ```

## Validation Checklist

### Always Verify POM Structure First

```bash
# Step 1: Read FULL pom.xml, not partial view
cat pom.xml
# Or use read_file with appropriate limit/pagination

# Step 2: Search for mismatched tags
grep -n "</dependencies>\|</dependencyManagement>\|<dependencies>\|<dependencyManagement>" pom.xml

# Step 3: Check that XML is valid using xmllint (if available)
xmllint --noout pom.xml  # Exit code 0 = valid

# Step 4: Read Maven docs for project structure reference
```

### Correct Structure Pattern

```xml
<project>
    ...
    <dependencies>
        <!-- Regular dependencies -->
        <dependency>...</dependency>
    </dependencies>
    
    <dependencyManagement>
        <dependencies>   <!-- ← ALWAYS have nested dependencies tag here -->
            <!-- Versions for declared dependencies -->
            <dependency>
                <groupId>org.springframework.cloud</groupId>
                <artifactId>spring-cloud-dependencies</artifactId>
                <version>${spring-cloud.version}</version>
                <type>pom</type>
                <scope>import</scope>
            </dependency>
            
            <!-- Flyway -->
            <dependency>
                <groupId>org.flywaydb</groupId>
                <artifactId>flyway-core</artifactId>
            </dependency>
        </dependencies>  <!-- ← Required closing tag -->
    </dependencyManagement>
    
    <build>
        ...
    </build>
</project>
```

### Quick Fix Commands

#### When you see "Unrecognised tag: 'dependencyManagement'"

This means `<dependencies>` and `</dependencies>` wrap the section. Remove them first, then re-add properly:

**Wrong structure (causes unrecognised tag error):**
```xml
<dependencyManagement>
    <dependencies>  <!-- This is correct -->
        ...
        </dependencies>
    </dependencyManagement>
```

**Incorrect - missing nested dependencies:**
```xml  
<!-- This causes the XML parser to throw "Unrecognised tag" because 
     dependencyManagement expects a <dependencies> child, not raw elements -->
<dependencyManagement>
    <dependency>...</dependency>  <!-- Error! Can't be here directly -->
</dependencyManagement>
```

#### When you see "end tag name must match start tag name" mismatch

Use `read_file` to read full file, then patch with exact whitespace:

```python
# Verify the current content matches exactly what you're patching against
current_content = read_file(path='backend/pom.xml')

# Then patch with EXACT old_string matching (including whitespace)
patch(
    mode='replace',
    path='backend/pom.xml',
    old_string='</dependency>\n<dependency>',  # Exact match required!
    new_string='</dependency>\n        <dependency>...'
)
```

## Common Mistakes to Avoid

### DO NOT - Partial POM reads cause false matches
Always read the full file before running patch operations. Reading partial content causes text mismatches even though the actual error is in a different section.

### DO NOT - Multiple simultaneous patches
When fixing multiple issues, fix ONE at a time:
1. First fix XML structure mismatch
2. Verify with `mvn validate` 
3. Then address other configuration issues separately

### DO - Test incrementally after each fix
```bash
# Don't just run full deploy cycle
cd backend
mvn validate   # ← Quick validation without starting the server
mvn compile    # ← Check compilation
mvn test       # ← Run specific test class if added
```

## References
- [Maven POM Reference](https://maven.apache.org/pom.html) — Official Maven documentation  
- [Spring Boot Parent POM Structure](https://docs.spring.io/spring-boot/docs/current/reference/htmlspring-pom.html) — Version management patterns  
