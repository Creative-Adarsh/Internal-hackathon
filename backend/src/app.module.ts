import { Module } from '@nestjs/common';
import { AppController } from './app.controller';
import { AppService } from './app.service';
import { PrismaModule } from './prisma/prisma.module';
import { UsersModule } from './users/users.module';
import { FamiliesModule } from './families/families.module';
import { FamilyMembersModule } from './family-members/family-members.module';
import { CentresModule } from './centres/centres.module';
import { MissingReportsModule } from './missing-reports/missing-reports.module';
import { FoundReportsModule } from './found-reports/found-reports.module';
import { MatchesModule } from './matches/matches.module';
import { NotificationsModule } from './notifications/notifications.module';
import { AuthModule } from './auth/auth.module';

@Module({
  imports: [PrismaModule, UsersModule, FamiliesModule, FamilyMembersModule, CentresModule, MissingReportsModule, FoundReportsModule, MatchesModule, NotificationsModule, AuthModule],
  controllers: [AppController],
  providers: [AppService],
})
export class AppModule {}
