# Step 1: Import libraries
import pandas as pd
import matplotlib.pyplot as plt
import seaborn as sns

# Step 2: Load dataset
file_path = r"C:/Users/vipul/Downloads/online_education_500.csv"
df = pd.read_csv(file_path)

# Step 3: Inspect and clean dataset
print(df.head())
print(df.info())
print(df.isnull().sum())

# Remove rows with missing grade/completion_date
df = df.dropna(subset=['grade', 'completion_date'])

# ----------------------------------
# Create derived column for time
df['time_spent_hours'] = df['total_time_minutes'] / 60
# ----------------------------------

# Step 4: Analyze engagement trends (Avg hours spent per course)
engagement_trends = df.groupby('course_name')['time_spent_hours'] \
                      .mean().sort_values(ascending=False)
print("\nEngagement Trends:\n", engagement_trends)

# Step 5: Completion percentages per student
# (Completed courses / total courses)
completion_per_student = df.groupby('student_id')['completed'] \
                           .mean().sort_values(ascending=False) * 100
print("\nCompletion % per Student:\n", completion_per_student)

# Step 6: Segment students by activity level
def activity_level(hours):
    if hours >= 60:
        return 'High'
    elif hours >= 30:
        return 'Medium'
    else:
        return 'Low'

df['activity_level'] = df['time_spent_hours'].apply(activity_level)
activity_counts = df['activity_level'].value_counts()
print("\nActivity Distribution:\n", activity_counts)

# Step 7: Correlate engagement & scores
correlation = df[['time_spent_hours', 'grade']].corr()
print("\nCorrelation (Hours vs Grade):\n", correlation)

# Step 8: Visualize top-performing courses by average grade
top_courses = df.groupby('course_name')['grade'] \
                .mean().sort_values(ascending=False).head(10)

plt.figure(figsize=(10,6))
sns.barplot(x=top_courses.values, y=top_courses.index)
plt.title('Top Performing Courses by Average Grade')
plt.xlabel('Average Grade')
plt.ylabel('Course Name')
plt.show()

# Step 9: Detect assignment/dropout patterns
df['assignments_missed'] = df['assignments_assigned'] - df['assignments_submitted']
dropouts = df[df['completed'] == False]  # students who never completed
print("\nDropout List:\n", dropouts[['student_id', 'course_name', 'assignments_missed']])

# Step 10: Popular courses by demographics (gender × course)
popular_courses = df.groupby(['gender', 'course_name']).size().reset_index(name='count')
top_courses_gender = popular_courses.sort_values(['gender', 'count'], ascending=[True, False])
print("\nPopular Courses by Gender:\n", top_courses_gender.head(10))
